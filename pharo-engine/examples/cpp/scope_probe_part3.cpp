#include <iostream>
#include <string>
using namespace std;
void part() {
#line 43 "student.cpp"
  int Row;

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

#line 45 "x.cpp"
}
