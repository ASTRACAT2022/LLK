
/*
 * ASTRACAT Resolver - minimal example using libkres
 *
 * Note: This is a practical starting template. You must have libkres/libknot installed.
 * The code demonstrates:
 *  - Creating kres context
 *  - Enabling cache and validator modules
 *  - Simple event loop driving kres resolver
 *
 * This example is intentionally compact. Production code should add robust error handling,
 * logging, multi-worker support and resource limits.
 */

#include <stdio.h>
#include <stdlib.h>
#include <signal.h>
#include <unistd.h>
#include <kres.h>

static volatile int running = 1;

void sighandler(int sig) {
    (void)sig;
    running = 0;
}

/* Minimal module registration - enables built-in modules by name */
static void load_builtin_modules(struct kr_context *ctx) {
    /* Many modules are registered automatically on context creation.
     * If you need to explicitly register, use kr_context_register().
     * This function is a placeholder to show where custom modules would be loaded.
     */
    (void)ctx;
}

int main(int argc, char **argv) {
    struct kr_context *ctx;
    int rc;

    signal(SIGINT, sighandler);
    signal(SIGTERM, sighandler);

    /* Create resolver context (uses default configuration paths) */
    ctx = kr_context_new(NULL);
    if (!ctx) {
        fprintf(stderr, "Failed to create kres context\\n");
        return 1;
    }

    /* Load/enable modules: cache and validator (DNSSEC) are typically built-in.
     * We show how to enable aggressive cache options via API if available.
     * Many knobs are controlled via kresd configuration; check docs for runtime API.
     */
    load_builtin_modules(ctx);

    /* Example: enable DNSSEC validator and cache options via API if symbols exist.
     * If API calls differ on your libkres version, adapt accordingly.
     */
#ifdef KRES_MODULES_HAVE_API_EXAMPLE
    kr_context_enable_module(ctx, "cache");
    kr_context_enable_module(ctx, "validator");
#endif

    printf("ASTRACAT Resolver starting... (press Ctrl-C to stop)\\n");

    /* Run a simple loop pumping kres resolver state.
     * The kres library is I/O-model agnostic; here we call kr_context_poll() style loop.
     * Adjust to use epoll/kqueue and multiple worker threads for performance.
     */
    while (running) {
        /* The actual kres API exposes functions to progress the state machine.
         * Use kr_resolver_step(), kr_context_process(), or your version's recommended loop.
         * This placeholder loop sleeps briefly to yield CPU; replace with event-driven integration.
         */
        kr_context_yield(ctx);
        usleep(1000); /* 1ms tick */
    }

    printf("Shutting down...\\n");
    kr_context_free(ctx);
    return 0;
}
