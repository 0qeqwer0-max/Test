#include <iostream>
#include <string>
using namespace std;
void part() {
#line 19 "student.cpp"
  
  double income[1000];
  int i;
  do {
      cin >> income[i];
      i++;
  } while (income[i-1]>0);

  int sum,min,max;
  for (int y = 0; y < 1000; y++) {
      sum += income[y];
      if (max<income[y]) {
          max = income[y];
      }
      if (min > income[y]) {
          min = income[y];
      }
  }
  cout << "Sum: "<< sum << endl;
  cout << "Max: " << max << endl;
  cout << "Min: " << min << endl;
  cout << "Count: " << i-1 << endl;
  cout << "AVG: " << sum/(i+1);
  
#line 31 "x.cpp"
}
