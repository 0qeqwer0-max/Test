void doubleIt(int &x)
{
    x = x * 2;
}
int main()
{
    int a = 5;
    doubleIt(a);
    cout << a;
}
