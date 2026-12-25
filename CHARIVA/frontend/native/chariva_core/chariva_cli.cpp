#include <iostream>
#include "chariva_core.h"

int main() {
  std::cout << "quiz percent: " << chariva_score_quiz(3, 4) << "%\n";
  std::cout << "favorites: " << chariva_count_favorites("[\"hanuman\",\"sita\"]") << "\n";
  return 0;
}
