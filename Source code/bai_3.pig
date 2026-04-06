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

positive_review = FILTER data BY sentiment == 'positive';

pos_grp = GROUP positive_review BY aspect;
pos_count = FOREACH pos_grp GENERATE
    group AS aspect,
    COUNT (positive_review) AS cnt;

pos_ordered = ORDER pos_count BY cnt DESC;
most_positive_aspect = LIMIT pos_ordered 1;


negative_review = FILTER data BY sentiment == 'negative';

neg_grp = GROUP negative_review BY aspect;
neg_count = FOREACH neg_grp GENERATE
    group AS aspect,
    COUNT (negative_review) AS cnt;

neg_ordered = ORDER neg_count BY cnt DESC;
most_negative_aspect = LIMIT neg_ordered 1;

STORE most_positive_aspect INTO '/src/bai3_positive' USING PigStorage(';');
STORE most_negative_aspect INTO '/src/bai3_negative' USING PigStorage(';');

