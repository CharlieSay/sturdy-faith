/// Word lists for the plain-text checks. Lowercase, unstemmed.
enum Stopwords {
    /// Common English function words. Never evidence of engaging with a passage.
    static let english: Set<String> = [
        "a", "about", "above", "after", "again", "against", "all", "am", "an", "and", "any", "are", "as", "at",
        "be", "because", "been", "before", "being", "below", "between", "both", "but", "by",
        "can", "cannot", "could", "did", "do", "does", "doing", "don", "down", "during",
        "each", "even", "ever", "every", "few", "for", "from", "further", "had", "has", "have", "having",
        "he", "her", "here", "hers", "herself", "him", "himself", "his", "how",
        "i", "if", "in", "into", "is", "it", "its", "itself", "just", "know", "like", "ll",
        "many", "me", "more", "most", "much", "must", "my", "myself", "no", "nor", "not", "now",
        "of", "off", "on", "once", "only", "or", "other", "ought", "our", "ours", "ourselves", "out", "over", "own",
        "re", "really", "same", "shall", "she", "should", "so", "some", "still", "such",
        "than", "that", "the", "their", "theirs", "them", "themselves", "then", "there", "these", "they",
        "this", "those", "through", "to", "too", "toward", "towards", "under", "until", "up", "upon", "us",
        "ve", "very", "was", "we", "were", "what", "when", "where", "which", "while", "who", "whom", "whose",
        "why", "will", "with", "would", "yet", "you", "your", "yours", "yourself", "yourselves",
        "also", "may", "might", "let", "get", "got", "today", "want", "need", "feel", "think", "help",
    ]

    /// Words so common in Scripture or in a devotional line that they prove nothing about
    /// today's passage ("God is good" fits every chapter). Not used for answer support.
    static let generic: Set<String> = [
        "god", "gods", "lord", "jesus", "christ", "father", "holy",
        "say", "says", "said", "saying", "tell", "told", "one", "man", "men", "people",
        "unto", "thee", "thou", "thy", "thine", "ye", "behold", "truly", "amen", "yes",
        "come", "comes", "came", "go", "goes", "went", "thing", "things", "make", "made",
        "good", "pray", "prayer",
        "asked", "answered", "replied", "called", "named", "spoke", "spoken",
        "everyone", "anyone", "someone", "whoever", "whatever", "nothing", "everything", "something",
        "unless", "whether", "though", "although", "time", "times", "way", "place",
    ]
}
