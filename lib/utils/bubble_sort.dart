List<int> bubbleSort(List<int> numbers) {
  final items = List<int>.from(numbers);

  for (var i = 0; i < items.length - 1; i++) {
    var swapped = false;

    for (var j = 0; j < items.length - i - 1; j++) {
      if (items[j] > items[j + 1]) {
        final temp = items[j];
        items[j] = items[j + 1];
        items[j + 1] = temp;
        swapped = true;
      }
    }

    if (!swapped) {
      break;
    }
  }

  return items;
}
