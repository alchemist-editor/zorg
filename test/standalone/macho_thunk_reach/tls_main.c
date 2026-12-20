extern unsigned bump(void);

int main(void) {
    return bump() == 1 && bump() == 2 ? 0 : 1;
}
