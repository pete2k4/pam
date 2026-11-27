# Laboratorul 4 – GemStore, pornind din lab3

Toată interfața din lab3: bannere, categorii, secțiuni, carduri, căutare, filtre,
sortare, favorite, detalii, galerie, culori, mărimi, recenzii și produse similare.
Datele catalogului se încarcă acum prin HTTP, iar „Add To Cart” trimite un POST.

## Pornire

```sh
cd /Users/pete/univer/pam/lab4
flutter pub get
open -a Simulator
flutter run
```

Selectează simulatorul iPhone dacă Flutter afișează mai multe dispozitive.
Pentru Android, pornește emulatorul Android în loc de `open -a Simulator`.

## Cum declanșezi eroarea de internet

Varianta recomandată pentru prezentare:

1. Pornește aplicația cu internet și așteaptă catalogul.
2. Apasă meniul din stânga sus pentru a afișa căutarea și filtrele.
3. Oprește internetul. Pe telefon dezactivează Wi-Fi și datele mobile. În simulatorul
   iOS dezactivează conexiunea Mac-ului, deoarece simulatorul o folosește pe aceasta.
4. Apasă **Refresh catalog**. Catalogul este înlocuit de Loading, apoi de
   **Could not load the catalog.** și mesajul de conexiune sau timeout.
5. Apasă **Retry** cu internetul tot oprit: eroarea rămâne.
6. Reactivează internetul și apasă **Retry**: catalogul revine.

Poți și să închizi complet aplicația și s-o redeschizi fără internet. Va afișa
aceeași eroare. O altă metodă de reîncărcare este tragerea listei în jos, de sus.
Timeout-ul este de 15 secunde; unele întreruperi de rețea sunt detectate imediat.

Pentru eroarea POST: deschide un produs cu internet, oprește conexiunea și apasă
**Add To Cart**. Apare mesajul de eroare cu **Retry**, fără confirmare falsă.
Reactivează internetul și reîncearcă. Culoarea și mărimea sunt trimise în JSON.

Aplicația nu citește un catalog local și nu revine la date locale după eroare.
Oprirea internetului este detectată la următoarea cerere HTTP: lansare, Refresh
sau Add To Cart. Ecranul deja încărcat nu dispare instantaneu la oprirea Wi-Fi.
Imaginile sunt păstrate în assets ca în lab3, pentru a păstra exact designul.

## HTTP și JSON

- GET `https://api.github.com/repos/pete2k4/pam/contents/lab3/assets/gemstore.json?ref=main`
  cu `Accept: application/vnd.github.raw+json`: API-ul REST GitHub returnează
  JSON-ul original din repository. Astfel produsele corespund imaginilor și
  componentelor din lab3. Fără autentificare și fără server local.
- POST `https://jsonplaceholder.typicode.com/posts`: primește produsul selectat,
  culoarea, mărimea și cantitatea 1. Confirmarea folosește ID-ul primit în răspuns.

POST-ul este demonstrativ: JSONPlaceholder nu salvează permanent coșul.
Favoritele și filtrele sunt păstrate în memorie, inclusiv după Refresh/Retry,
și se pierd la repornirea aplicației.

Serializare: `CartRequest.toJson()` → `jsonEncode` → corpul cererii POST.
Deserializare: corpul răspunsului → `jsonDecode` → `StoreModel.fromJson()` →
entitățile `StoreData` și `Product`. JSON-ul din `test/fixtures` este folosit
doar de teste și nu este inclus în assets ale aplicației.

Documentație: [GitHub Contents API](https://docs.github.com/en/rest/repos/contents#get-repository-content),
[JSONPlaceholder](https://jsonplaceholder.typicode.com/).

## Clean Architecture și fluxul datelor

```text
lib/
  presentation/
    screens/       Ecranele din lab3
    widgets/       Componentele reutilizabile din lab3 și CatalogError
    state/         CatalogCubit: Loading, Success, Empty, Error
  domain/
    entities/      Datele magazinului, produselor și selecției pentru coș
    repositories/  Contractul CatalogRepository și eroarea aplicației
    use_cases/     GetCatalog și AddToCart
  data/
    models/        JSON → entități; selecție coș → JSON
    data_sources/  Cereri HTTP GET și POST, status codes și timeout
    repositories/ Implementarea contractului și traducerea erorilor
  main.dart        Construiește și conectează dependențele prin constructori
```

`HomeScreen → CatalogCubit → GetCatalog → CatalogRepository →
CatalogRepositoryImpl → CatalogRemoteDataSource → HTTP GET`.
Răspunsul JSON este transformat în entități, apoi Cubit emite starea și
`BlocBuilder` actualizează interfața. La eroare apare `CatalogError` cu Retry.

`ProductScreen → AddToCart → CatalogRepository → CatalogRepositoryImpl →
CatalogRemoteDataSource → HTTP POST`. Butonul afișează încărcarea și blochează
apăsările repetate până la răspuns. Erorile permit reîncercarea.

Domain nu importă Flutter, HTTP, JSON sau cod din Presentation/Data.
Presentation depinde doar de Domain. Data implementează contractul din Domain.
Nu sunt necesare conturi, baze de date, generatoare de cod sau alte funcții noi.

## Verificare

```sh
flutter analyze
flutter test
```
