from logic import check_combinations

def get_input():
    N = int(input("Number of bottles N corresponding to different beverages: "))
    beverages = []
    for i in range(N):
        beverages.append(int(input("Size of bottle: ")))
    X = int(input("amount of beverage they plan to consume: "))
    out=check_combinations(beverages, X,N)
    return out