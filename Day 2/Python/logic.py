def check_combinations(beverages,X,N):
    beverages.sort()

    for i in range(N-2):
        left,right=i+1,N-1
        while left<right:
            total=beverages[i]+beverages[left]+beverages[right]
            if total==X:
                return True
            elif total<X:
                left+=1
            else:
                right-=1
    return False
