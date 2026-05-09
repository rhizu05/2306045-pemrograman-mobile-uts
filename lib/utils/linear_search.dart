int linearSearch(List<int> numbers, int target) {
  for (var i = 0; i < numbers.length; i++) {
    if (numbers[i] == target) {
      return i;
    }
  }

  return -1;
}
