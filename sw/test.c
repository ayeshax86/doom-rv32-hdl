// sums a[i] = i*2 for i=0..7 using a stack array; expected return = 56
int main(void) {
    int a[8];
    int sum = 0;
    for (int i = 0; i < 8; i++) a[i] = i << 1;
    for (int i = 0; i < 8; i++) sum += a[i];
    return sum;
}
