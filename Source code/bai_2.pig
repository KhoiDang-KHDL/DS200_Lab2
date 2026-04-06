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

category_grp = GROUP data BY category;
category_count = FOREACH category_grp GENERATE
    group AS category,
    COUNT (data) AS cnt;

aspect_grp = GROUP data BY aspect;
aspect_count = FOREACH aspect_grp GENERATE
    group AS aspect,
    COUNT (data) AS cnt;

-- ====================================================================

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

word_grp = GROUP words BY word;
--word_group bao gồm cột group: tên nhóm do pig tự tạo, cột thứ 2 có tên = tên của bảng mình GROUP
--(group, words: [những dòng dữ liệu có cùng group])

word_count = FOREACH word_grp GENERATE
    group AS word,
    COUNT (words) AS cnt;

over_500_count_word_grps = FILTER word_count BY cnt > 500;

STORE category_count INTO '/src/bai2_category' USING PigStorage(';');
STORE aspect_count INTO '/src/bai2_aspect' USING PigStorage(';');
STORE over_500_count_word_grps INTO '/src/bai2_word500' USING PigStorage(';');

