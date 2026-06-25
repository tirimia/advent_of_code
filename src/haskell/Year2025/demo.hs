{-# LANGUAGE OverloadedStrings #-}

import Control.Applicative
import Data.List
import Data.Text hiding (any, isPrefixOf, isSuffixOf, map, reverse)

-- >>> [1,2,3] <**> [(+ 1), (* 2)]
-- [2,2,3,4,4,6]

-- >>> [(+ 1), (* 2)] <*> [1,2,3]
-- [2,3,4,2,4,6]

skipPrefixes :: [String]
skipPrefixes = ["pre"]

skipSuffixes :: [String]
skipSuffixes = ["suff"]

isNoisy :: String -> Bool
isNoisy str = noisyPrefix || noisySuffix
  where
    noisyPrefix = (`isPrefixOf` str) `any` skipPrefixes
    noisySuffix = (`isSuffixOf` str) `any` skipSuffixes

-- | Potentially nicer variant
isNoisy' :: String -> Bool
isNoisy' str =
  (`isPrefixOf` str) `any` skipPrefixes
    || (`isSuffixOf` str) `any` skipSuffixes

-- | Brother uhh, done to "dry" isNoisy'
isNoisy'' :: String -> Bool
isNoisy'' str = noisyPrefix || noisySuffix
  where
    fil pred xs = (`pred` str) `any` xs
    noisySuffix = fil isSuffixOf skipSuffixes
    noisyPrefix = fil isPrefixOf skipPrefixes

newtype Score = Score
  {sNum :: Maybe Int}

data Maybe' a = Just' a | Nothing'

diffLastTwo :: [Score] -> Maybe Int
diffLastTwo scores = case reverse scores of
  (last : second : _) -> (-) <$> sNum last <*> sNum second -- liftA2 (-) (sNum last) (sNum second)
  _ -> Nothing

-- >>> diffLastTwo [Score (Just 80), Score (Just 100)]
-- Just 20

-- >>> diffLastTwo [Score (Just 100), Score (Just 20)]
-- Just (-80)

-- >>> diffLastTwo [Score (Just 100)]
-- Nothing

-- >>> diffLastTwo []
-- Nothing

newtype Result = Result {ref :: Maybe Text}
  deriving (Show)

newtype SearchResponse = SearchResponse {results :: [Maybe Result]}
  deriving (Show)

addSuffix :: Text -> Text -> Either () Text
addSuffix suffix to = case to of
  "oops" -> Left ()
  _ -> Right $ suffix <> to

enrich :: SearchResponse -> Text -> Either () SearchResponse
enrich resp suffix = do
  rezs' <- traverse (traverse enrichResult) (results resp)
  pure resp {results = rezs'}
  where
    enrichResult res = do
      ref' <- mapM (addSuffix suffix) (ref res)
      pure res {ref = ref'}

-- >>> enrich (SearchResponse [Just $ Result $ Just "he", Nothing]) "he"
-- Right (SearchResponse {results = [Just (Result {ref = Just "hehe"}),Nothing]})

-- >>> enrich (SearchResponse [Just $ Result $ Just "oops"]) "he"
-- Left Err

{-
func (response *SearchResponse) AddBaseToSearchResponseRefs(publicBaseURL string) error {
	for _, result := range response.Results {
		if result == nil {
			continue
		}

		if result.Ref != nil {
			joined, err := url.JoinPath(publicBaseURL, *result.Ref)
			if err != nil {
				return err
			}
			result.Ref = &joined
		}
	}

	return nil
}
-}
