#include "chariva_core.h"

extern "C" int chariva_score_quiz(int correct, int total) {
  if (total <= 0 || correct < 0) return 0;
  if (correct > total) correct = total;
  return (correct * 100) / total;
}

extern "C" int chariva_count_favorites(const char* serialized) {
  if (serialized == nullptr) return 0;
  int count = 0;
  for (const char* p = serialized; *p != '\0'; ++p) {
    if (*p == '"') ++count;
  }
  return count / 2;
}
