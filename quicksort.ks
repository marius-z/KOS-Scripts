function QuickSort{
	local parameter InputArray.
	local parameter lowindex is 0.
	local parameter highindex is InputArray:length-1.
	
	if lowindex < highindex {
		local pi is Partition(InputArray,lowindex,highindex).
		QuickSort(InputArray,lowindex,pi-1).
		QuickSort(InputArray,pi+1,highindex).
	}
	local function Partition {
		local parameter Array.
		local parameter low.
		local parameter high.
		local pivot is Array[high].
		local i is (low-1).
		from {local j is low.} until not(j<=high) step {set j to j+1.} do {
			if Array[j]<pivot {
				set i to i+1.
				swap(Array,i,j).
			}
		}
		swap (Array, i+1, high).
		return (i+1).
	}
	local function Swap {
		local parameter Array1.
		local parameter index1.
		local parameter index2. 
		local temp is array1[index1].
		set Array1[Index1] to Array1[index2].
		set Array1[index2] to temp.        
	}
}
function cast{
  parameter a,b,p is 0.
  if a:typename=b return a.
  if b="List"{set p to list(). for i in a p:add(i). return p.}
  if b="Queue"{set p to queue(). for i in a p:push(i). return p.}
  if b="Stack"{
    local l is stack().
    set p to stack(). for i in a p:push(i).
    for i in p l:push(i). return l.}}
		
function to_l{parameter c. return cast(c,"List").}

function sort{
  parameter l,c,p is to_l(l):copy.
  function qs{parameter A,lo,hi.
    if lo<hi{local p is pt(A, lo, hi). qs(A, lo, p). qs(A, p + 1, hi).}}
  function pt{parameter A, lo, hi, pivot is A[lo], i is lo-1, j is hi+1.
    until 0 {
      until 0 {set j to j-1. if c(A[j],pivot)<=0 break.}
      until 0 {set i to i+1. if c(A[i],pivot)>=0 break.}
      if i<j{local s is A[i]. set A[i] to A[j]. set A[j] to s.} else return j.
    }
  }
  qs(p,0,p:length-1). return cast(p,l:typename).
}

function sortAscending {
	parameter l.

	return sort(l, {parameter a,b. return a-b.}).
}

function sortDescending {
	parameter l.

	return sort(l, {parameter a,b. return b-a.}).
}