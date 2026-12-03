module GY12 where
import Data.Char (isSpace, toUpper)
import Data.List (group, sort, maximumBy)
import Data.Ord (comparing)
----------------------------------
-- Gyakorló feladatok: Futáshossz-kódolás
----------------------------------

-- Definiáljuk azt a függvényt, amely az egymás után ismétlődő elemeket tömöríti.
-- Az eredményben az ismétlődések helyett rendezett párokat szúr be, amelyek tartalmazzák
-- az eredeti elemet és azt, hogy hányszor ismétlődött egymás után.
-- Csak a szomszédos ismétlődéseket vonjuk össze: ha egy elem később újra előfordul, az új párt kap.
-- Segítség: használjuk a Data.List modul group függvényét.
-- Pl. compress "abbccccb" == [('a',1),('b',2),('c',4),('b',1)]
--     compress "aabaa" == [('a',2),('b',1),('a',2)]
--     compress [1,1,1,2,3,3] == [(1,3),(2,1),(3,2)]
--     compress "" == []
compress :: Eq a => [a] -> [(a, Int)]
compress = map (\x -> (head x, length x)) . group

-- Definiáljuk azt a függvényt, amely az előbbi módon tömörített formából előállítja az eredeti listát,
-- azaz minden (x, n) pár helyére n darab x-et tesz. Ha egy párban a darabszám 0, az elem nem kerül be az eredménybe.
-- Pl. decompress [('a',4),('x',2),('d',5),('b',6)] == "aaaaxxdddddbbbbbb"
--     decompress [('a',0),('b',2)] == "bb"
--     decompress [(1,3),(2,1),(3,2)] == [1,1,1,2,3,3]
--     take 10 (decompress (zip ['a'..'z'] [1..])) == "abbcccdddd"
decompress :: Eq a => [(a, Int)] -> [a]
decompress = concat . map (\(x, n) -> replicate n x)

----------------------------------
-- Függvénykompozíció matematikában
----------------------------------
{-
Matematikából ismerős művelet: két függvényből egy harmadikat készítünk úgy, hogy
egymás után alkalmazzuk őket, az egyik eredménye a másik bemenete lesz.

Ha  g : A -> B  és  f : B -> C  függvények, akkor a kompozíciójuk:
  f ∘ g : A -> C
  (f ∘ g)(x) = f(g(x))

Olvasva: "f a g után". Először g-t alkalmazzuk x-re, majd a kapott eredményre f-et.
Vagyis a kompozíciót jobbról balra olvassuk, ugyanúgy, ahogy f(g(x))-et is belülről kifelé értékeljük ki.

Példa: legyen  f(x) = x + 1  és  g(x) = 2 * x
  (f ∘ g)(3) = f(g(3)) = f(6) = 7
  (g ∘ f)(3) = g(f(3)) = g(4) = 8
A sorrend tehát számít, a kompozíció nem kommutatív: f ∘ g ≠ g ∘ f

Viszont asszociatív:
  (f ∘ g) ∘ h = f ∘ (g ∘ h)
mindkettő azt jelenti, hogy x-re h-t, majd g-t, majd f-et alkalmazzuk. Ezért a zárójel el is hagyható: f ∘ g ∘ h

Fontos feltétel, hogy a függvények "illeszkedjenek": g értékkészlete (B) egyezzen meg f értelmezési tartományával (B).
Nem csak számokon működik. Pl.
  hossz : Szöveg -> ℕ          hossz("alma") = 4
  páros : ℕ -> Logikai         páros(4) = igaz
  páros ∘ hossz : Szöveg -> Logikai
  (páros ∘ hossz)("alma") = páros(hossz("alma")) = páros(4) = igaz
Itt a fordított sorrend (hossz ∘ páros) értelmetlen is: logikai értéknek nincs hossza.

Az értelmezési tartományok és értékkészletek leírása pontosan az, amit Haskellben a típusok kifejeznek.
-}

----------------------------------
-- Függvénykompozíció Haskellben
----------------------------------
{-
Haskellben a kompozíció a (.) operátor, a ∘ jel helyett:
  (.) :: (b -> c) -> (a -> b) -> a -> c
Ugyanaz, mint fent: g :: a -> b, f :: b -> c, és f . g :: a -> c.
A típusváltozók biztosítják, hogy a függvények illeszkedjenek, különben típushibát kapunk.

Próbáljuk ki GHCi-ben:
  ((+ 1) . (* 2)) 3            -- 7, mint (f ∘ g)(3)
  ((* 2) . (+ 1)) 3            -- 8, mint (g ∘ f)(3)
  (even . length) "alma"       -- True, mint (páros ∘ hossz)("alma")
  :t even . length             -- Foldable t => t a -> Bool, a "páros ∘ hossz : Szöveg -> Logikai" megfelelője
  :t length . even             -- típushiba, mint a hossz ∘ páros
  :t (.)

A kompozíció jobbra köt (infixr) és 9-es kötési erősségű, ez a legerősebb az operátorok között.
A függvényalkalmazás viszont még ennél is erősebben köt, ezért vigyázzunk:
  even . length "alma"         -- HIBÁS: even . (length "alma") lenne, de length "alma" nem függvény, hanem szám
  (even . length) "alma"       -- helyes
  even . length $ "alma"       -- helyes, a $ köt a leggyengébben
-}

-- Definiáljuk a kompozíció műveletét (Prelude: (.)).
-- Segítség: a -> jobbra köt, így a típus (b -> c) -> (a -> b) -> (a -> c) alakban is olvasható,
-- vagyis felfogható két- és háromparaméteres függvényként is.
-- Pl. compose (+ 1) (* 2) 3 == 7
--     compose (* 2) (+ 1) 3 == 8
--     compose even length "alma" == True
--     compose length words "a kompozicio jobbrol balra olvasando" == 5
compose :: (b -> c) -> (a -> b) -> a -> c
compose f g x = f (g x)

----------------------------------
-- Kompozíció és eta-redukció
----------------------------------
{-
Az előző órán láttuk az eta-redukciót: f x = g x  helyett írhatjuk, hogy  f = g.
Ha egy függvény törzse több függvény egymás utáni alkalmazása, akkor a kompozícióval a paramétert
a kifejezés végére hozhatjuk, és utána elhagyhatjuk:
  f x = g (h x)                -- a paraméter "be van zárva" h mellé, nem hagyható el
  f x = (g . h) x              -- kompozícióval: a paraméter a legvégére került
  f   = g . h                  -- eta-redukció

Pl.
  evenLength xs = even (length xs)
  evenLength xs = (even . length) xs
  evenLength    = even . length

Azt az írásmódot, amelyben a paramétert kiírjuk, pointful stílusnak nevezzük.
Azt, amelyben a paraméter nem szerepel, csak a függvények és műveletek, pointfree stílusnak.
-}

----------------------------------
-- Egymás után ismétlődő elemek redukálása
----------------------------------

-- Definiáljuk azt a függvényt, amely megszünteti az elemek egymás utáni ismétlődéseit.
-- Segítség: a group függvény a szomszédos azonos elemeket csoportokba szervezi, pl.
--   group [1,1,2,2,1,1] == [[1,1],[2,2],[1,1]]
-- Ezután minden csoportból elég egyetlen elem.
-- Pl. reduce [1,1,2,2,1,1] == [1,2,1]
--     reduce "Mississippi" == "Misisipi"
--     reduce "aaa" == "a"
--     reduce "" == ""
reduce :: Eq a => [a] -> [a]
reduce = map head . group

----------------------------------
-- Feladatok kompozícióval
----------------------------------
-- A következő feladatokat kompozícióval, pointfree stílusban adjuk meg, ahol csak lehet.

-- Definiáljuk azt a függvényt, ami egy listáról eldönti, hogy az tartalmaz-e elemet.
-- Segítség: a függvény neve árulkodik a felhasználandó függvényekről.
-- Pl. notNull [1,2,3] == True
--     notNull "alma" == True
--     notNull [[]] == True
--     notNull [] == False
notNull :: [a] -> Bool
notNull = not . null

-- Definiáljuk az even függvényt a kompozíció és operátor szeletek felhasználásával (Prelude: even).
-- Pl. myEven 4 == True
--     myEven 7 == False
--     myEven 0 == True
--     myEven (-3) == False
myEven :: Integral a => a -> Bool
myEven = (== 0) . (`mod` 2)

{-
Az iterate függvény egy kezdőértékre újra és újra alkalmaz egy függvényt, és a részeredmények végtelen listáját adja:
  iterate :: (a -> a) -> a -> [a]
  iterate f x == [x, f x, f (f x), f (f (f x)), ...]
Próbáljuk ki GHCi-ben:
  take 5 (iterate (* 2) 1)     -- [1,2,4,8,16]
  take 5 (iterate (+ 3) 0)     -- [0,3,6,9,12]
-}

-- Definiáljuk azt a függvényt, amely megadja a csak 1-es számjegyekből álló számok végtelen sorozatát,
-- szigorúan monoton növekvő sorrendben: 1, 11, 111, 1111, ...
-- Segítség: használjuk az iterate függvényt, a lépést pedig operátor szeletek kompozíciójaként adjuk meg.
-- Pl. take 5 numbersMadeOfOnes == [1,11,111,1111,11111]
--     numbersMadeOfOnes !! 19 == 11111111111111111111
numbersMadeOfOnes :: [Integer]
numbersMadeOfOnes = iterate ((+1) . (*10)) 1

-- Definiáljuk azt a függvényt, amely egy szöveg elejéről eldobja a szóközöket.
-- Segítség: használjuk a dropWhile és a Data.Char modul isSpace függvényét.
-- Pl. dropSpaces "" == ""
--     dropSpaces "hi  h i " == "hi  h i "
--     dropSpaces "     hi  h i " == "hi  h i "
dropSpaces :: String -> String
dropSpaces = dropWhile isSpace

-- Definiáljuk azt a függvényt, amely a szöveg elejéről és végéről is elhagyja a szóközöket.
-- A megoldásban használjuk az előbb megadott dropSpaces, a reverse és a kompozíció műveletét.
-- Feltehetjük, hogy a szöveg véges.
-- Pl. trim "   hi  h i   " == "hi  h i"
--     trim "hi    h i" == "hi    h i"
--     trim "     " == ""
trim :: String -> String
trim = reverse . dropSpaces . reverse . dropSpaces

----------------------------------
-- Dupla map
----------------------------------

-- Definiáljuk azt a függvényt, amely a megadott függvényt egy listák listájában levő összes elemre alkalmazza.
-- Induljunk ki egy listakifejezésből, és lépésenként alakítsuk át, amíg el nem jutunk a legtömörebb alakig.
-- Pl. mapMap (+ 1) [[1,2],[6,2],[5,4]] == [[2,3],[7,3],[6,5]]
--     mapMap toUpper ["alma", "korte"] == ["ALMA","KORTE"]
--     mapMap even [[1,2],[],[4]] == [[False,True],[],[True]]
mapMap :: (a -> b) -> [[a]] -> [[b]]
mapMap = map . map

----------------------------------
-- Kezdőbetűk, monogram
----------------------------------

-- Definiáljuk azt a függvényt, amely egy adott név kezdőbetűit adja meg. A megoldást kompozícióval adjuk meg.
-- Segítség: nem a nagybetűket kell megadni, hanem a nevek kezdőbetűit.
-- A neveket érdemes külön kezelni, a felbontáshoz és összeépítéshez használjuk a words és unwords függvényeket.
-- Pl. firstLetters "Haskell" == "H"
--     firstLetters "Haskell Brooks Curry" == "H B C"
--     firstLetters "alan mathison Turing" == "a m T"
--     firstLetters "  Simon   Peyton  Jones " == "S P J"
firstLetters :: String -> String
firstLetters = unwords . map (take 1) . words


-- Definiáljuk azt a függvényt, amely előállítja egy név monogramját.
-- Segítség: induljunk ki az előbbi függvény megoldásából, és bővítsük ki úgy, hogy minden betű után egy pont is szerepeljen.
-- Pl. monogram "Haskell Brooks Curry" == "H. B. C."
--     monogram "Alan Mathison Turing" == "A. M. T."
--     monogram "Simon Peyton Jones" == "S. P. J."
monogram :: String -> String
monogram = unwords . map ((++ ".") . (take 1)) . words

----------------------------------
-- Egyedi elemek
----------------------------------

-- Definiáljuk azt a függvényt, amely megadja egy lista elemeit úgy, hogy minden elem legfeljebb egyszer forduljon elő,
-- és az elemek szigorúan monoton növekvő sorrendben legyenek. Feltehetjük, hogy a lista véges.
-- Segítség: szükség lesz a group és a Data.List modul sort függvényére.
--   sort :: Ord a => [a] -> [a]    -- növekvő sorrendbe rendezi a listát: sort [3,1,2] == [1,2,3]
-- Pl. uniq "" == ""
--     uniq "Mississippi" == "Mips"
--     uniq [3,1,2,1,3,3] == [1,2,3]
--     uniq "abracadabra" == "abcdr"
uniq :: Ord a => [a] -> [a]
uniq = map head . group . sort

longestWords :: String -> String
longestWords = maximumBy (comparing length) . words
