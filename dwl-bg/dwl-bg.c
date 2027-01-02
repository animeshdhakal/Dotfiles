#define _GNU_SOURCE
#include <errno.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

#include <wayland-client.h>

#include "image.h"
#include "wlr-layer-shell-unstable-v1-client-protocol.h"

struct output_state {
    struct wl_list link;
    struct app_state *app;
    uint32_t name;
    struct wl_output *wl_output;
    struct wl_surface *surface;
    struct zwlr_layer_surface_v1 *layer_surface;
    struct wl_buffer *buffer;
    struct wl_shm_pool *pool;
    void *shm_data;
    size_t shm_size;
    int scale;
    int width;
    int height;
    int buf_w;
    int buf_h;
};

struct app_state {
    struct wl_display *display;
    struct wl_registry *registry;
    struct wl_compositor *compositor;
    struct wl_shm *shm;
    struct zwlr_layer_shell_v1 *layer_shell;
    struct wl_list outputs;
    WaylockImage image;
};

static volatile sig_atomic_t stop_flag = 0;

static void handle_signal(int sig) {
    (void)sig;
    stop_flag = 1;
}

static void destroy_output_shm(struct output_state *out) {
    if (out->buffer) {
        wl_buffer_destroy(out->buffer);
        out->buffer = NULL;
    }
    if (out->pool) {
        wl_shm_pool_destroy(out->pool);
        out->pool = NULL;
    }
    if (out->shm_data && out->shm_data != MAP_FAILED) {
        munmap(out->shm_data, out->shm_size);
        out->shm_data = NULL;
        out->shm_size = 0;
    }
    out->buf_w = 0;
    out->buf_h = 0;
}

static void destroy_output(struct output_state *out) {
    destroy_output_shm(out);
    if (out->layer_surface) zwlr_layer_surface_v1_destroy(out->layer_surface);
    if (out->surface) wl_surface_destroy(out->surface);
    if (out->wl_output) wl_output_release(out->wl_output);
    wl_list_remove(&out->link);
    free(out);
}

static void render_output(struct output_state *out) {
    if (out->width <= 0 || out->height <= 0 || !out->surface) return;

    int bw = out->width * out->scale;
    int bh = out->height * out->scale;
    if (bw <= 0 || bh <= 0) return;

    if (!out->buffer || out->buf_w != bw || out->buf_h != bh) {
        destroy_output_shm(out);

        size_t stride = (size_t)bw * 4;
        size_t size = stride * (size_t)bh;

        int fd = waylock_create_shm_fd(size);
        if (fd < 0) {
            fprintf(stderr, "dwl-bg: failed to create shm fd: %s\n", strerror(errno));
            return;
        }

        void *data = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
        if (data == MAP_FAILED) {
            fprintf(stderr, "dwl-bg: mmap failed: %s\n", strerror(errno));
            close(fd);
            return;
        }

        struct wl_shm_pool *pool = wl_shm_create_pool(out->app->shm, fd, (int32_t)size);
        close(fd);
        if (!pool) {
            munmap(data, size);
            return;
        }

        struct wl_buffer *buffer = wl_shm_pool_create_buffer(
            pool, 0, bw, bh, (int32_t)stride, WL_SHM_FORMAT_XRGB8888
        );
        if (!buffer) {
            wl_shm_pool_destroy(pool);
            munmap(data, size);
            return;
        }

        waylock_image_fill_xrgb(&out->app->image, (uint32_t *)data, bw, bh);

        out->pool = pool;
        out->buffer = buffer;
        out->shm_data = data;
        out->shm_size = size;
        out->buf_w = bw;
        out->buf_h = bh;
    }

    wl_surface_set_buffer_scale(out->surface, out->scale);
    wl_surface_attach(out->surface, out->buffer, 0, 0);
    wl_surface_damage_buffer(out->surface, 0, 0, bw, bh);
    wl_surface_commit(out->surface);
}

static void layer_surface_configure(
    void *data,
    struct zwlr_layer_surface_v1 *layer_surface,
    uint32_t serial,
    uint32_t width,
    uint32_t height
) {
    struct output_state *out = data;
    out->width = (int)width;
    out->height = (int)height;
    zwlr_layer_surface_v1_ack_configure(layer_surface, serial);
    render_output(out);
}

static void layer_surface_closed(void *data, struct zwlr_layer_surface_v1 *layer_surface) {
    (void)layer_surface;
    struct output_state *out = data;
    destroy_output(out);
}

static const struct zwlr_layer_surface_v1_listener layer_surface_listener = {
    .configure = layer_surface_configure,
    .closed = layer_surface_closed,
};

static void output_geometry(
    void *data, struct wl_output *wl_output, int32_t x, int32_t y,
    int32_t physical_width, int32_t physical_height, int32_t subpixel,
    const char *make, const char *model, int32_t transform
) {
    (void)data; (void)wl_output; (void)x; (void)y;
    (void)physical_width; (void)physical_height; (void)subpixel;
    (void)make; (void)model; (void)transform;
}

static void output_mode(
    void *data, struct wl_output *wl_output, uint32_t flags,
    int32_t width, int32_t height, int32_t refresh
) {
    (void)data; (void)wl_output; (void)flags;
    (void)width; (void)height; (void)refresh;
}

static void output_done(void *data, struct wl_output *wl_output) {
    (void)wl_output;
    struct output_state *out = data;
    if (out->width > 0 && out->height > 0 && out->layer_surface) {
        render_output(out);
    }
}

static void output_scale(void *data, struct wl_output *wl_output, int32_t factor) {
    (void)wl_output;
    struct output_state *out = data;
    if (factor > 0) {
        out->scale = factor;
    }
}

static const struct wl_output_listener output_listener = {
    .geometry = output_geometry,
    .mode = output_mode,
    .done = output_done,
    .scale = output_scale,
};

static void create_layer_surface(struct output_state *out) {
    if (out->layer_surface || !out->app->compositor || !out->app->layer_shell) return;

    out->surface = wl_compositor_create_surface(out->app->compositor);
    if (!out->surface) return;

    /* Empty input region so background never eats clicks */
    struct wl_region *empty = wl_compositor_create_region(out->app->compositor);
    if (empty) {
        wl_surface_set_input_region(out->surface, empty);
        wl_region_destroy(empty);
    }

    out->layer_surface = zwlr_layer_shell_v1_get_layer_surface(
        out->app->layer_shell,
        out->surface,
        out->wl_output,
        ZWLR_LAYER_SHELL_V1_LAYER_BACKGROUND,
        "wallpaper"
    );
    if (!out->layer_surface) {
        wl_surface_destroy(out->surface);
        out->surface = NULL;
        return;
    }

    zwlr_layer_surface_v1_set_size(out->layer_surface, 0, 0);
    zwlr_layer_surface_v1_set_anchor(
        out->layer_surface,
        ZWLR_LAYER_SURFACE_V1_ANCHOR_TOP |
        ZWLR_LAYER_SURFACE_V1_ANCHOR_BOTTOM |
        ZWLR_LAYER_SURFACE_V1_ANCHOR_LEFT |
        ZWLR_LAYER_SURFACE_V1_ANCHOR_RIGHT
    );
    zwlr_layer_surface_v1_set_exclusive_zone(out->layer_surface, -1);
    zwlr_layer_surface_v1_add_listener(out->layer_surface, &layer_surface_listener, out);
    wl_surface_commit(out->surface);
}

static void registry_global(
    void *data, struct wl_registry *registry, uint32_t name,
    const char *interface, uint32_t version
) {
    struct app_state *app = data;

    if (strcmp(interface, wl_compositor_interface.name) == 0) {
        uint32_t v = version < 4 ? version : 4;
        app->compositor = wl_registry_bind(registry, name, &wl_compositor_interface, v);
    } else if (strcmp(interface, wl_shm_interface.name) == 0) {
        app->shm = wl_registry_bind(registry, name, &wl_shm_interface, 1);
    } else if (strcmp(interface, zwlr_layer_shell_v1_interface.name) == 0) {
        uint32_t v = version < 4 ? version : 4;
        app->layer_shell = wl_registry_bind(registry, name, &zwlr_layer_shell_v1_interface, v);
    } else if (strcmp(interface, wl_output_interface.name) == 0) {
        uint32_t v = version < 3 ? version : 3;
        struct wl_output *wl_out = wl_registry_bind(registry, name, &wl_output_interface, v);
        struct output_state *out = calloc(1, sizeof(*out));
        if (!out) {
            wl_output_release(wl_out);
            return;
        }
        out->app = app;
        out->name = name;
        out->wl_output = wl_out;
        out->scale = 1;
        wl_list_insert(&app->outputs, &out->link);
        wl_output_add_listener(wl_out, &output_listener, out);
        if (app->compositor && app->layer_shell) {
            create_layer_surface(out);
        }
    }
}

static void registry_global_remove(void *data, struct wl_registry *registry, uint32_t name) {
    (void)registry;
    struct app_state *app = data;
    struct output_state *out, *tmp;
    wl_list_for_each_safe(out, tmp, &app->outputs, link) {
        if (out->name == name) {
            destroy_output(out);
            break;
        }
    }
}

static const struct wl_registry_listener registry_listener = {
    .global = registry_global,
    .global_remove = registry_global_remove,
};

int main(int argc, char **argv) {
    if (argc != 2) {
        fprintf(stderr, "usage: %s <image.jpg|image.png>\n", argv[0]);
        return 1;
    }

    signal(SIGINT, handle_signal);
    signal(SIGTERM, handle_signal);

    struct app_state app;
    memset(&app, 0, sizeof(app));
    wl_list_init(&app.outputs);

    if (waylock_image_load(argv[1], &app.image) != 0) {
        fprintf(stderr, "dwl-bg: failed to load image '%s'\n", argv[1]);
        return 1;
    }

    app.display = wl_display_connect(NULL);
    if (!app.display) {
        fprintf(stderr, "dwl-bg: failed to connect to Wayland display\n");
        waylock_image_free(&app.image);
        return 1;
    }

    app.registry = wl_display_get_registry(app.display);
    wl_registry_add_listener(app.registry, &registry_listener, &app);
    wl_display_roundtrip(app.display);

    if (!app.compositor || !app.shm || !app.layer_shell) {
        fprintf(stderr, "dwl-bg: compositor missing required globals (compositor/shm/layer_shell)\n");
        wl_display_disconnect(app.display);
        waylock_image_free(&app.image);
        return 1;
    }

    struct output_state *out;
    wl_list_for_each(out, &app.outputs, link) {
        create_layer_surface(out);
    }
    wl_display_roundtrip(app.display);

    while (!stop_flag && wl_display_dispatch(app.display) >= 0) {
        /* wait for events */
    }

    struct output_state *tmp;
    wl_list_for_each_safe(out, tmp, &app.outputs, link) {
        destroy_output(out);
    }
    if (app.layer_shell) zwlr_layer_shell_v1_destroy(app.layer_shell);
    if (app.shm) wl_shm_destroy(app.shm);
    if (app.compositor) wl_compositor_destroy(app.compositor);
    if (app.registry) wl_registry_destroy(app.registry);
    wl_display_disconnect(app.display);
    waylock_image_free(&app.image);
    return 0;
}
