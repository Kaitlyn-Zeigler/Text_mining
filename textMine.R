#I followed this resource as a reference: https://www.tidytextmining.com/sentiment
#And this one: https://www.tidytextmining.com/topicmodeling

#install.packages("gutenbergr")
#install.packages("tidytext")
#install.packages("topicmodels")
#install.packages("textdata")

#Store needed libraries
library(gutenbergr)
library(dplyr)
library(stringr)
library(tidytext)
library(topicmodels)
library(textdata)
library(wordcloud)
library(reshape2)
library(forcats)
library(ggplot2)
library(tidyr)

theme_set(theme_bw())

#Download the text data-- "Little Women" by Louisa May Alcott
options(gutenbergr_cache_type = "persistent")
bookTB <- gutenberg_download(514)

#Clean the data
bookTB <- bookTB |>
  #Remove the title and chapter titles
  slice(-(1:66)) |>
  #Assign chapter number to each of the text lines
  mutate(chapter = cumsum(str_detect(text, regex("CHAPTER ")))) |> 
  #Replace apostrophes to be detected for stopwords
  mutate(text = str_replace_all(text, "’", "'")) |> 
  unnest_tokens(word, text) |> 
  #Remove stopwords
  anti_join(stop_words)

#Get the 15 most common words
bookTB |> 
  count(word, sort=TRUE) |> 
  slice(1:15) |> 
  ggplot(aes(fct_reorder(word, n), n)) + geom_point() + labs(x="Word", y="Count")

#Count the number of positive and negative words for each chapter 
#using the bing lexicon
book_sentiment <- bookTB |>
  inner_join(get_sentiments("bing")) |>
  count(index = chapter, sentiment) |>
  pivot_wider(names_from = sentiment, values_from = n, values_fill = 0) |> 
  #Value showing if there are more positive or negative words overall for the chapter
  mutate(sentiment = positive - negative)

#Graph the sentiment for each chapter 
ggplot(book_sentiment, aes(index, sentiment)) + geom_col()+
  labs(x = "Chapter", y="Sentiment")

#Get the sentiment for each word and count how many times it appears
word_sentiment <- bookTB |>
  inner_join(get_sentiments("bing")) |>
  count(word, sentiment, sort = TRUE) |>
  ungroup()

#Plot the 10 highest positive and 10 highest negative words
word_sentiment |>
  group_by(sentiment) |>
  slice_max(n, n = 10) |> 
  ungroup() |>
  mutate(word = reorder(word, n)) |>
  ggplot(aes(n, word, fill = sentiment)) +
  geom_col(show.legend = FALSE) +
  facet_wrap(~sentiment, scales = "free_y") +
  labs(x = "Contribution to sentiment",
       y = NULL)

#Make a word cloud with the top 50 words (just for fun)
#Bigger words are the more common ones
bookTB |>
  inner_join(get_sentiments("bing")) |>
  count(word, sentiment, sort = TRUE) |>
  acast(word ~ sentiment, value.var = "n", fill = 0) |>
  comparison.cloud(colors = c("lightBlue", "Blue"),
                   max.words = 50, scale = c(2, 0.75))


#LDA----------------

#Removing the character names
names <- c("jo", "jo's", "meg's", "beth's", "amy's", "meg", "beth", "amy", "laurie", "demi", "aunt", "kate", "sallie",  
           "marmee", "hannah", "march", "john", "bhaer", "teddy", "brooke", "laurence", "fred")

bookTB <- bookTB |>
  filter(!word %in% names)

#Format the book data as a matrix (I used AI to help me with this step) 
bookDat <- bookTB |>
  count(chapter, word) |> 
  cast_dtm(chapter, word, n)

#Create the LDA model for 2 topics
lda <- LDA(bookDat, k = 2, control = list(seed = 1234))

#Get the topics 
topics <- tidy(lda, matrix = "beta")
topics 

#Group the words by topic and get the top 15 for each
top_terms <- topics |>
  group_by(topic) |>
  slice_max(beta, n = 15) |> 
  ungroup() |>
  arrange(topic, -beta)

#Graph the top terms for each topic
top_terms |>
  mutate(term = reorder_within(term, beta, topic)) |>
  ggplot(aes(beta, term, fill = factor(topic))) +
  geom_col(show.legend = FALSE) +
  facet_wrap(~ topic, scales = "free") +
  scale_y_reordered() + labs(x = "Beta", y="Word", title="Top Words for Each Topic")