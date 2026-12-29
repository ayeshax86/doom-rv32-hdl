static const unsigned char message[] = "A";
static volatile unsigned int total = 7;
static volatile unsigned int zero_initialized;

int main(void) {
    // Force a memory read of the character even when optimizing.
    const volatile unsigned char *first = message;
    unsigned int letter = *first;
    unsigned int initial_total = total;

    if (zero_initialized != 0)
        return 1;

    total = initial_total + letter;
    unsigned int updated_total = total;

    if (letter != 'A')
        return 2;
    if (initial_total != 7)
        return 3;

    return updated_total;  // Expected: 72.
}
