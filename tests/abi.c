/* External SDK compatibility probe; no SDK code is distributed here. */
#include <stdio.h>
#include <string.h>
#include <jinn.h>
#include <jinn_sdk.h>
int main(int argc, char **argv) {
    const char *identity = jinn_sdk_identity_json();
    if (argc != 2 || !identity) return 2;
    if (!strstr(identity, JINN_SDK_VERSION) || !strstr(identity, JINN_SDK_BUILD_ID)) {
        fputs("linked SDK identity differs from headers\n", stderr); return 1;
    }
    if (!strcmp(argv[1], "renderer")) {
        if (JINN_ABI_VERSION != 44 || jinn_abi_version() != 44 ||
            !strstr(identity, "\"JINN_ABI_VERSION\":44")) return 1;
        puts("renderer ABI 44: pass");
    } else if (!strcmp(argv[1], "runtime")) {
        if (JINN_RT_ABI_VERSION != 3 || !strstr(identity, "\"JINN_RT_ABI_VERSION\":3")) return 1;
        puts("runtime ABI 3: pass");
    } else return 2;
    puts(identity);
    return 0;
}
