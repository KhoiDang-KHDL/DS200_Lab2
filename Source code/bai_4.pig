data = LOAD 'hdfs://localhost:9000/data/pig_lab/hotel-review.csv' USING PigStorage(';') AS (id:int, review:chararray, aspect:chararray, category:chararray, sentiment:chararray);
stop_words = LOAD 'hdfs://localhost:9000/data/pig_lab/stopwords.txt' USING PigStorage() AS (word);

data = FOREACH data GENERATE
    LOWER(review) AS review,
    category,
    aspect,
    sentiment;

data = FOREACH data GENERATE
    REPLACE(review, '[,.&@!%+/\\\\:?><*\']','') AS review,
    category,
    aspect,
    sentiment;

data = FOREACH data GENERATE
    REPLACE(review, '[0-9]+','') AS review,
    category,
    aspect,
    sentiment;

data = FOREACH data GENERATE
    REPLACE(review, '[-^]',' ') AS review,
    category,
    aspect,
    sentiment;

data = FILTER data BY NOT review IS NULL;
data = FILTER data BY NOT review == '';


words = FOREACH data GENERATE
    FLATTEN(TOKENIZE(review)) AS word,
    category,
    aspect,
    sentiment;

joined_words = JOIN words BY word LEFT OUTER, stop_words BY word;
no_stopwords = FILTER joined_words BY stop_words::word IS NULL;

words = FOREACH no_stopwords GENERATE 
    words::word AS word, 
    words::category AS category, 
    words::aspect AS aspect, 
    words::sentiment AS sentiment;


positive_words = FILTER words BY sentiment == 'positive';

pos_cat_word_grp = GROUP positive_words BY (category, word);
pos_count = FOREACH pos_cat_word_grp GENERATE
    group.category AS category,
    group.word AS word,
    COUNT(positive_words) AS cnt;


pos_cat_grp = GROUP pos_count BY category;
top5_positive = FOREACH pos_cat_grp {
    -- Bên trong mỗi category, sắp xếp số lượng giảm dần
    sorted = ORDER pos_count BY cnt DESC;
    -- Lấy 5 dòng đầu tiên
    top5 = LIMIT sorted 5;
    -- Xuất ra: Tên category và Danh sách 5 từ đó
    GENERATE group AS category, top5.(word, cnt);
}

negative_words = FILTER words BY sentiment == 'negative';


neg_cat_word_grp = GROUP negative_words BY (category, word);
neg_count = FOREACH neg_cat_word_grp GENERATE
    group.category AS category,
    group.word AS word,
    COUNT(negative_words) AS cnt;

neg_cat_grp = GROUP neg_count BY category;
top5_negative = FOREACH neg_cat_grp {
    sorted = ORDER neg_count BY cnt DESC;
    top5 = LIMIT sorted 5;
    GENERATE group AS category, top5.(word, cnt);
}

STORE top5_positive INTO '/src/bai4_positive' USING PigStorage(';');
STORE top5_negative INTO '/src/bai4_negative' USING PigStorage(';');