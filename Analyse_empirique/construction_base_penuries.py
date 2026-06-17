from pypdf import PdfReader
import pandas as pd
import re
import requests
from bs4 import BeautifulSoup


## Liste des generiques (CGPT)
pdfliste = "Listegeneriques.pdf"
generiques = PdfReader(f"Data/{pdfliste}")
liste_generiques = "".join(page.extract_text() or "" for page in generiques.pages)
DC = re.findall(r"Dénomination commune\s*:\s*(.*?)(?=Dénomination commune|$)", liste_generiques,re.DOTALL)
DC_dictionnaire = []

for bloc in DC:
    # garde uniquement ce qui est avant "Voie" ou "ANSM" (même si c'est sur une autre ligne)
    propre = re.split(r"\b(?:Voie|ANSM)\b", bloc, maxsplit=1)[0]
    propre = propre.replace("[", " ").replace("]", " ")
    propre = " ".join(propre.split())

    DC_dictionnaire.append(propre)


## Creation et mise en forme de la base de donnée
f_csv = "10-05-2026.csv"# insérer le nom du .csv
medoc = pd.read_csv(f"Data/{f_csv}")
medoc = medoc[(medoc["Produit(s) de santé"] == "Médicaments")]
medoc = medoc[(medoc["Statut"] == "Tension d'approvisionnement") | (medoc["Statut"] == "Rupture de stock")]
medoc.drop(
    columns=["Date de mise à jour", "Date de création", "Date de début de situation", "Date de remise à disposition","Produit(s) de santé"],
    inplace=True
)
medoc.insert(2, "Laboratoire exploitant", None)
medoc.insert(4, "Date de début", None)
medoc.insert(6, "Groupe générique (OUI/NON)", None)

for i, row in medoc.iterrows():
    medoc.loc[i, "Groupe générique (OUI/NON)"] = "NON"
    DCI = row["Titre"]
    DCI = "".join(re.findall(r"\[(.*?)\]", DCI))
    DCI = re.sub(r",", " +", DCI)

    for matcher in DC_dictionnaire :
        if matcher == DCI.upper() :
            medoc.loc[i, "Groupe générique (OUI/NON)"] = "OUI"
            break
        else :
            pass

    url_med = row["URL de la page"]
    response = requests.get(url_med)
    soup = BeautifulSoup(response.text, "html.parser")

    if row["Statut"] == "Rupture de stock" :
        DateDebut = soup.find("div", class_ = "tags bg-danger")
    else : 
        DateDebut = soup.find("div", class_ = "tags bg-warning")

    Date = DateDebut.find("span", class_= "period").text.strip()
    Date = Date[-10:]
    medoc.loc[i,"Date de début"] = Date

    Laboratoire = soup.find("div", class_ = "table-products-desc module-block")
    Laboratoire_exploitant = Laboratoire.find_all("div", class_ = "content wysiwyg-content")[-1].text.strip()
    medoc.loc[i,"Laboratoire exploitant"] = Laboratoire_exploitant


## Resultats
print(medoc["Statut"].value_counts())
print(medoc["Groupe générique (OUI/NON)"].value_counts())
print(medoc["Laboratoire exploitant"].value_counts())
medoc.to_csv(f"BDD_{f_csv}.csv", index=False)