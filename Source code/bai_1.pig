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

final_result = FOREACH no_stopwords GENERATE 
    words::word AS word, 
    words::category AS category, 
    words::aspect AS aspect, 
    words::sentiment AS sentiment;

STORE final_result INTO '/src/bai1_output' USING PigStorage(';');

