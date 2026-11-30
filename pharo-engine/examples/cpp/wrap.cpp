#include <iostream>
#include <string>
using namespace std;

void part1() {
#line 1 "student.cpp"
// Array:
  
int x [11];
  for (int i=0; i<11; i++)
    {
      cin >> x[i];
    }
  int y;
  cin >> y;
  for (int i=0; i<11; i++)
    {
      if (y==x[i])
      {
        cout << "Element Number: " << i+1;
      }
    }
  
//---------------------------------------------
#line 26 "wrap.cpp"
}

void part2() {
#line 19 "student.cpp"
  
  double income[1000];
  int i;
  do {
      cin >> income[i];
      i++
  } while (income[i-1]>0);

  int sum,min,max;
  for (int y = 0; y < 1000; y++) {
      sum += invome[y];
      if (max<income[y]) {
          max = income[y];
      }
      if (min > income[y]) {
          min = income[y];
      }
  }
  cout << "Sum: "<< sum; endl;
  cout << "Max: " << max; endl;
  cout << "Min: " << min; endl;
  cout << "Count: " << i-1; endl;
  cout << "AVG: " << sum/(i+1);
  
//-----------------------------------------------
#line 56 "wrap.cpp"
}

void part3() {
#line 44 "student.cpp"

  int course[6][6]; string G[6];
  int sum;
  for (int Row = 0; Row < 6; Row++) {
      cout << "Enter student Number: " << Row+1 << endl;
  }
  for (int Col = 0; Col < 6; Col++) {
      cout << "Enter Course Number" << Col+1 << endl;
    cin >> course[Row][Col];
    sum += course[Row][Col];
    course [Row][5]=sum;
  }

  if ((sum/s)>=85) {
      G[Row]="Ex";
  }
  else if ((sum/s)>=75) {
      G[Row]="VG";
  }
  else if ((sum/s)>=65) {
      G[Row]="G";
  }
  else if ((sum/s)>=50) {
      G[Row]="Pass";
  }
  else{
    G[Row]="FAILL, BIG ZERO, KA7KA KEBERA"
  }
  for (int Row = 0; Row < 6; Row++) {
      cout << Row+1 << endl;
  }
  for (int Col = 0; Col < 6; Col++) {
      cout << course[Row][Col] << endl;
  }
  cout << G[Row] << endl;
  cout << "\n ------------------------------ \n" << endl;

#line 98 "wrap.cpp"
}

