from math import*
x = -2.235 * 10 ** -2
y = 2.23
z = 15.221
s = ((exp(abs(x - y)) * abs(x - y) ** (x + y)) / (atan(x) + atan(z))) + (x ** 6 + log10(y) ** 2) ** (1/3)
print("s = {0:.2f}".format(s))