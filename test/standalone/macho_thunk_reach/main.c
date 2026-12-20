extern int near_start(void);

int main(void) {
    return near_start() > 0 ? 0 : 1;
}
