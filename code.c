#include <stdio.h>

extern void display_string(char *s);
extern long get_string_length(char *s);
extern void reverse_string(char *s, long len);
extern long check_palindrome(char *s, long len);
extern long search_character(char *s, char c);

int main(void) {
    char s[100];
    printf("Enter a string: ");
    scanf("%99s", s);

    printf("\nYou entered: ");
    display_string(s);
    printf("\n");

    long len = get_string_length(s);
    printf("Length = %ld\n", len);

    long pal = check_palindrome(s, len);
    printf("Palindrome? %s\n", pal ? "Yes" : "No");

    reverse_string(s, len);
    printf("Reversed: ");
    display_string(s);
    printf("\n");

    char ch;
    printf("Enter character to search: ");
    scanf(" %c", &ch);
    long count = search_character(s, ch);
    printf("Character '%c' found %ld time(s)\n", ch, count);

    return 0;
}
