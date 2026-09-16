#include <stdint.h>
#include <stdbool.h>

typedef struct Vector2 {
    float x;
    float y;
} Vector2;

typedef enum ColorFormat {
    COLOR_RGB = 1,
    COLOR_RGBA = 2
} ColorFormat;

typedef void (*CallbackFn)(int code, const char* msg);

int calculate_sum(int a, int b);
void set_callback(CallbackFn cb);
Vector2 create_vector(float x, float y);
