#include <stdio.h>

#define N 10
int A[N] = {4, 7, 2, 3, 8, 1, 5, 9, 6, 10};
int B[N] = {4, 7, 2, 3, 8, 1, 5, 9, 6, 10};

/////////////////////////// Bubble Sort /////////////////////////////

/* Notice that, since bubble-sort always swaps side-by-side elements, we 
    only need to pass to the function the position of one of these. */
void swapBubble(int *a) {
    int buffer = *a;
    *a = *(a+1);
    *(a+1) = buffer;
}

void bubbleSort(int *a) {
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N-i-1; j++)
            if (a[j] > a[j+1]){
                swapBubble(a+j);
                printArray(a);
            }
}


///////////////////////////////////////////////////////////////////////////

/////////////////////////// Insertion Sort /////////////////////////////

/* For insertion sort, there is not actually a swap between two elements, but 
   rather we move the elemetns in the lower part of the array to the right 
   until the insert position is found. */
void slideElementRight(int *a) {
    *(a+1) = *a;
}

void insertionSort(int *a) {    
    for (int i = 1; i < N; i++) {
        int j = i - 1;
        int key = a[i];
        while (j >= 0 && a[j] > key) {
            slideElementRight(a+j);
            j--;
            printArray(a);
        }
        a[j+1] = key;
    }
}

///////////////////////////////////////////////////////////////////////////

/////////////////////////// Print function & Main /////////////////////////

void printArray(int *a) {
    printf("List: ");
    for (int i = 0; i < N; i++) {
        printf("%d, ", a[i]);
    }
    printf("\n");
}

int main() {
    printf("Bubble Sort:\n");
    printArray(A);
    bubbleSort(A);
    printf("\nInsertion Sort:\n");
    printArray(B);
    insertionSort(B);
}