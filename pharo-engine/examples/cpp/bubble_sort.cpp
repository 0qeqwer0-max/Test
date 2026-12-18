#include <iostream>
using namespace std;
int main() 
{
    int array[4] = { 100, 80, 10, 30 };

    for (int i = 0; i < 4 - 1; i++){
        for (int k = 0; k < 4 - i - 1; k++)
        {
            if(array[k] > array[k + 1])
            {
                int temp = array[k];
                array[k] = array[k + 1];
                array[k + 1] = temp;
            }
        }

    }
    cout << "Sorted array: ";
    for (int i = 0; i < 4; i++) {
        cout << array[i] << " ";
    }
    cout << endl;
}
