#ifndef CHARIVA_CORE_H
#define CHARIVA_CORE_H

#ifdef __cplusplus
extern "C" {
#endif

int chariva_score_quiz(int correct, int total);
int chariva_count_favorites(const char* serialized);

#ifdef __cplusplus
}
#endif

#endif
