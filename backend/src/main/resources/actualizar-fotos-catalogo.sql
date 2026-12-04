-- Corrige las rutas numeradas del catálogo inicial en bases existentes.
-- Las condiciones conservan las fotos y fichas modificadas después de la carga inicial.

UPDATE producto SET imagen_url = '/img_2.png' WHERE sku = 'PROD-TXT-001' AND BINARY nombre = '3-GEL SUSP' AND BINARY presentacion <=> 'Caja x 20 Sobres' AND imagen_url = '/img_1.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-002' AND BINARY nombre = 'ABRILAR E.F. JARABE' AND BINARY presentacion <=> 'Frasco x 200 ML' AND imagen_url = '/img_2.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-003' AND BINARY nombre = 'ACIBELMAX COMPRIMIDOS' AND BINARY presentacion <=> 'Caja x 100' AND imagen_url = '/img_3.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-004' AND BINARY nombre = 'ACICLOVIR 200 MG' AND BINARY presentacion <=> 'Caja x 35 tabletas' AND imagen_url = '/img_4.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-005' AND BINARY nombre = 'ACICLOVIR 5% CREMA' AND BINARY presentacion <=> 'Tubo x 15 GR' AND imagen_url = '/img_5.png';
UPDATE producto SET imagen_url = '/img_17.png' WHERE sku = 'PROD-TXT-006' AND BINARY nombre = 'ACIDO FUSIDICO 2% CREMA' AND BINARY presentacion <=> 'Tubo x 15 GR' AND imagen_url = '/img_6.png';
UPDATE producto SET imagen_url = '/img_16.png' WHERE sku = 'PROD-TXT-007' AND BINARY nombre = 'ACIDO FOLICO 0.5 MG' AND BINARY presentacion <=> 'Caja x 100 tabletas' AND imagen_url = '/img_7.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-008' AND BINARY nombre = 'ACIDO TRANEXAMICO 500 MG' AND BINARY presentacion <=> 'Caja x 20 tabletas' AND imagen_url = '/img_8.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-009' AND BINARY nombre = 'ACROBRONQUIOL COMPUESTO JARABE' AND BINARY presentacion <=> 'Frasco x 120 ML' AND imagen_url = '/img_9.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-010' AND BINARY nombre = 'ACTIMEN 500MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_10.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-011' AND BINARY nombre = 'ADALAT OROS 30MG' AND BINARY presentacion <=> 'Caja x 30 Comprimidos' AND imagen_url = '/img_11.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-012' AND BINARY nombre = 'AERO-OM 40 MG/ML GOTAS' AND BINARY presentacion <=> 'Frasco x 15 ML' AND imagen_url = '/img_12.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-013' AND BINARY nombre = 'AFLAREX 0.1% OFTALMICO' AND BINARY presentacion <=> 'Frasco x 5 ML' AND imagen_url = '/img_13.png';
UPDATE producto SET imagen_url = '/img_33.png' WHERE sku = 'PROD-TXT-014' AND BINARY nombre = 'ALBENDAZOL 200 MG' AND BINARY presentacion <=> 'Caja x 100 tabletas' AND imagen_url = '/img_14.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-015' AND BINARY nombre = 'ALERCET 10 MG' AND BINARY presentacion <=> 'Caja x 100 tabletas' AND imagen_url = '/img_15.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-016' AND BINARY nombre = 'ALERCAS 5 MG' AND BINARY presentacion <=> 'Caja x 30 tabletas' AND imagen_url = '/img_16.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-017' AND BINARY nombre = 'ALERFAST 180 MG' AND BINARY presentacion <=> 'Caja x 10 tabletas' AND imagen_url = '/img_17.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-018' AND BINARY nombre = 'ALERGICAL D NF JARABE' AND BINARY presentacion <=> 'Frasco x 60 ML' AND imagen_url = '/img_18.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-019' AND BINARY nombre = 'ALERLIV 5 MG' AND BINARY presentacion <=> 'Caja x 10 tabletas' AND imagen_url = '/img_19.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-020' AND BINARY nombre = 'ALERPRIV 10 MG' AND BINARY presentacion <=> 'Caja x 100 tabletas' AND imagen_url = '/img_20.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-021' AND BINARY nombre = 'ALFATIL 250 MG/5ML SUSP.' AND BINARY presentacion <=> 'Frasco x 100 ML' AND imagen_url = '/img_21.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-022' AND BINARY nombre = 'ALIVIAMAX RAPIDA ACCION' AND BINARY presentacion <=> 'Caja x 100 cápsulas' AND imagen_url = '/img_22.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-023' AND BINARY nombre = 'AMBROMED' AND BINARY presentacion <=> 'Caja x 100 comprimidos' AND imagen_url = '/img_23.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-024' AND BINARY nombre = 'AMOVAL 500 MG' AND BINARY presentacion <=> 'Caja x 100 cápsulas' AND imagen_url = '/img_24.png';
UPDATE producto SET imagen_url = '/img_62.png' WHERE sku = 'PROD-TXT-025' AND BINARY nombre = 'AMOXICILINA 500 MG + ACIDO CLAVULANICO 125 MG' AND BINARY presentacion <=> 'Caja x 100 tabletas' AND imagen_url = '/img_25.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-026' AND BINARY nombre = 'ANDROCUR 50MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_26.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-027' AND BINARY nombre = 'ANFIBOL 200MG' AND BINARY presentacion <=> 'Caja x 10 Tabletas' AND imagen_url = '/img_27.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-028' AND BINARY nombre = 'APIRON 250MG/5ML JBE' AND BINARY presentacion <=> 'Frasco x 60 ML' AND imagen_url = '/img_28.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-029' AND BINARY nombre = 'ARTRILASE 37.5/325MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_29.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-030' AND BINARY nombre = 'ARTRONIL FORTE CAPSULAS' AND BINARY presentacion <=> 'Caja x 100' AND imagen_url = '/img_30.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-031' AND BINARY nombre = 'ARTROSAMIN 1.5GR/2.5GR SOBRES' AND BINARY presentacion <=> 'Caja x 15' AND imagen_url = '/img_31.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-032' AND BINARY nombre = 'ASAWIN 81MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_32.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-033' AND BINARY nombre = 'ATARAX 10 MG' AND BINARY presentacion <=> 'Caja x 30 tabletas' AND imagen_url = '/img_33.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-034' AND BINARY nombre = 'ATEPLAX 75MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_34.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-035' AND BINARY nombre = 'ATIZOR 200MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_35.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-036' AND BINARY nombre = 'ATORVASTATINA 20 MG' AND BINARY presentacion <=> 'Caja x 30 tabletas' AND imagen_url = '/img_36.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-037' AND BINARY nombre = 'ATURAL 850MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_37.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-038' AND BINARY nombre = 'AZITRIN 200MG/5ML JBE' AND BINARY presentacion <=> 'Frasco x 15 ML' AND imagen_url = '/img_38.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-039' AND BINARY nombre = 'AZITROX 200MG/5ML JBE' AND BINARY presentacion <=> 'Frasco x 30 ML' AND imagen_url = '/img_39.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-040' AND BINARY nombre = 'AZITROMICINA 500 MG' AND BINARY presentacion <=> 'Caja x 15 tabletas' AND imagen_url = '/img_40.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-041' AND BINARY nombre = 'AMBROXOL 30 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_41.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-042' AND BINARY nombre = 'AMIKACINA 100MG/2ML' AND BINARY presentacion <=> 'Caja x 1 Ampolla' AND imagen_url = '/img_42.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-043' AND BINARY nombre = 'AMIKACINA 500MG/2ML' AND BINARY presentacion <=> 'Caja x 100 Ampollas' AND imagen_url = '/img_43.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-044' AND BINARY nombre = 'AMINOFILINA 250MG/10ML' AND BINARY presentacion <=> 'Caja x 100 Ampollas' AND imagen_url = '/img_44.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-045' AND BINARY nombre = 'AMIODARONA 200 MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_45.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-046' AND BINARY nombre = 'AMITRIPTILINA 25 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_46.png';
UPDATE producto SET imagen_url = '/img_59.png' WHERE sku = 'PROD-TXT-047' AND BINARY nombre = 'AMLODIPINO 10 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_47.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-048' AND BINARY nombre = 'AMOXICILINA 125 MG/5ML' AND BINARY presentacion <=> 'Frasco x 60 ML' AND imagen_url = '/img_48.png';
UPDATE producto SET imagen_url = '/img_66.png' WHERE sku = 'PROD-TXT-049' AND BINARY nombre = 'AMOXICILINA 250 MG/5ML' AND BINARY presentacion <=> 'Frasco x 60 ML' AND imagen_url = '/img_49.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-050' AND BINARY nombre = 'AMOXICILINA 500 MG' AND BINARY presentacion <=> 'Caja x 500 Cápsulas' AND imagen_url = '/img_50.png';
UPDATE producto SET imagen_url = '/img_11.png' WHERE sku = 'PROD-TXT-051' AND BINARY nombre = 'AMOXICILINA 875 MG + ACIDO CLAVULANICO 125 MG' AND BINARY presentacion <=> 'Caja x 14 Tabletas' AND imagen_url = '/img_51.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-052' AND BINARY nombre = 'AMPICILINA 1 G' AND BINARY presentacion <=> 'Caja x 100 Frascos' AND imagen_url = '/img_52.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-053' AND BINARY nombre = 'AMPICILINA 500 MG' AND BINARY presentacion <=> 'Caja x 100 Cápsulas' AND imagen_url = '/img_53.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-054' AND BINARY nombre = 'APRONAX 550 MG' AND BINARY presentacion <=> 'Caja x 60 Tabletas' AND imagen_url = '/img_54.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-055' AND BINARY nombre = 'ARADOI 50 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_55.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-056' AND BINARY nombre = 'ARTRICAM 15 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_56.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-057' AND BINARY nombre = 'ARTRIDEN 4 MG' AND BINARY presentacion <=> 'Caja x 10 Tabletas' AND imagen_url = '/img_57.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-058' AND BINARY nombre = 'ARTRINEO 200 MG' AND BINARY presentacion <=> 'Caja x 20 Cápsulas' AND imagen_url = '/img_58.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-059' AND BINARY nombre = 'ARTROFLEX 1.5 G' AND BINARY presentacion <=> 'Caja x 30 Sobres' AND imagen_url = '/img_59.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-060' AND BINARY nombre = 'ARTROX 90 MG' AND BINARY presentacion <=> 'Caja x 14 Tabletas' AND imagen_url = '/img_60.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-061' AND BINARY nombre = 'ASAWIN 81 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_61.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-062' AND BINARY nombre = 'ATEPLAX 75 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_62.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-063' AND BINARY nombre = 'ATIZOR 200 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_63.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-064' AND BINARY nombre = 'ATORVASTATINA 20 MG' AND BINARY presentacion <=> 'Caja x 30 tabletas' AND imagen_url = '/img_64.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-065' AND BINARY nombre = 'ATURAL 850 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_65.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-066' AND BINARY nombre = 'AZITRIN 200MG/5ML JBE' AND BINARY presentacion <=> 'Frasco x 15 ML' AND imagen_url = '/img_66.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-067' AND BINARY nombre = 'AZITROX 200MG/5ML JBE' AND BINARY presentacion <=> 'Frasco x 30 ML' AND imagen_url = '/img_67.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-068' AND BINARY nombre = 'AZITROMICINA 500 MG' AND BINARY presentacion <=> 'Caja x 15 tabletas' AND imagen_url = '/img_68.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-069' AND BINARY nombre = 'ALCOHOL 70%' AND BINARY presentacion <=> 'Botella x 1 L' AND imagen_url = '/img_69.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-070' AND BINARY nombre = 'ALGODON' AND BINARY presentacion <=> 'Bolsa x 100 G' AND imagen_url = '/img_70.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-071' AND BINARY nombre = 'AGUA OXIGENADA 10 VOL' AND BINARY presentacion <=> 'Botella x 120 ML' AND imagen_url = '/img_71.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-072' AND BINARY nombre = 'APRACUR FORTE' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_72.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-073' AND BINARY nombre = 'ACETAMINOFEN 500 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_73.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-074' AND BINARY nombre = 'ACICLOVIR 800 MG' AND BINARY presentacion <=> 'Caja x 35 Tabletas' AND imagen_url = '/img_74.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-075' AND BINARY nombre = 'AEROFLUX JARABE' AND BINARY presentacion <=> 'Frasco x 120 ML' AND imagen_url = '/img_75.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-076' AND BINARY nombre = 'ALBENDAZOL 400 MG' AND BINARY presentacion <=> 'Caja x 50 Tabletas' AND imagen_url = '/img_76.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-077' AND BINARY nombre = 'ALERGINA 10 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_77.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-078' AND BINARY nombre = 'ALIVIUM 400 MG' AND BINARY presentacion <=> 'Caja x 20 Cápsulas' AND imagen_url = '/img_78.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-079' AND BINARY nombre = 'ALOPURINOL 300 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_79.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-080' AND BINARY nombre = 'ALPRAZOLAM 0.5 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_80.png';
UPDATE producto SET imagen_url = '/img_47.png' WHERE sku = 'PROD-TXT-081' AND BINARY nombre = 'AMBROXOL 15 MG/5ML JARABE' AND BINARY presentacion <=> 'Frasco x 120 ML' AND imagen_url = '/img_81.png';
UPDATE producto SET imagen_url = '/img_53.png' WHERE sku = 'PROD-TXT-082' AND BINARY nombre = 'AMIKACINA 500 MG/2ML INYECTABLE' AND BINARY presentacion <=> 'Caja x 1 Ampolla' AND imagen_url = '/img_82.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-083' AND BINARY nombre = 'AMINOFILINA 100 MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_83.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-084' AND BINARY nombre = 'AMIODARONA 200 MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_84.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-085' AND BINARY nombre = 'AMITRIPTILINA 25 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_85.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-086' AND BINARY nombre = 'AMLODIPINO 5 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_86.png';
UPDATE producto SET imagen_url = '/img_69.png' WHERE sku = 'PROD-TXT-087' AND BINARY nombre = 'AMOXICILINA 500 MG' AND BINARY presentacion <=> 'Caja x 100 Cápsulas' AND imagen_url = '/img_87.png';
UPDATE producto SET imagen_url = '/img_66.png' WHERE sku = 'PROD-TXT-088' AND BINARY nombre = 'AMOXICILINA 250 MG/5ML SUSPENSION' AND BINARY presentacion <=> 'Frasco x 60 ML' AND imagen_url = '/img_88.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-089' AND BINARY nombre = 'AMPICILINA 500 MG' AND BINARY presentacion <=> 'Caja x 100 Cápsulas' AND imagen_url = '/img_89.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-090' AND BINARY nombre = 'ANTALGINA 500 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_90.png';
UPDATE producto SET imagen_url = '/img_105.png' WHERE sku = 'PROD-TXT-091' AND BINARY nombre = 'ASPIRINA 100 MG' AND BINARY presentacion <=> 'Caja x 100 Tabletas' AND imagen_url = '/img_91.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-092' AND BINARY nombre = 'ATENOLOL 100 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_92.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-093' AND BINARY nombre = 'ATORVASTATINA 10 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_93.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-094' AND BINARY nombre = 'AZITROMICINA 500 MG' AND BINARY presentacion <=> 'Caja x 3 Tabletas' AND imagen_url = '/img_94.png';
UPDATE producto SET imagen_url = '/img_119.png' WHERE sku = 'PROD-TXT-095' AND BINARY nombre = 'AZITROMICINA 200 MG/5ML SUSPENSION' AND BINARY presentacion <=> 'Frasco x 15 ML' AND imagen_url = '/img_95.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-096' AND BINARY nombre = 'ACETILCISTEINA 600 MG' AND BINARY presentacion <=> 'Caja x 10 Sobres' AND imagen_url = '/img_96.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-097' AND BINARY nombre = 'ACIDO ALENDRONICO 70 MG' AND BINARY presentacion <=> 'Caja x 4 Tabletas' AND imagen_url = '/img_97.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-098' AND BINARY nombre = 'ACIDO MICOFENOLICO 500 MG' AND BINARY presentacion <=> 'Caja x 50 Tabletas' AND imagen_url = '/img_98.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-099' AND BINARY nombre = 'ACIDO URSODEOXICOLICO 300 MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_99.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-100' AND BINARY nombre = 'ACIDO VALPROICO 250 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_100.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-101' AND BINARY nombre = 'ACTRON 600 MG' AND BINARY presentacion <=> 'Caja x 10 Cápsulas' AND imagen_url = '/img_101.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-102' AND BINARY nombre = 'ADACEL' AND BINARY presentacion <=> 'Jeringa Prellenada' AND imagen_url = '/img_102.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-103' AND BINARY nombre = 'ADRENALINA 1 MG/ML' AND BINARY presentacion <=> 'Caja x 100 Ampollas' AND imagen_url = '/img_103.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-104' AND BINARY nombre = 'AGRASTAT 0.25 MG/ML' AND BINARY presentacion <=> 'Frasco x 50 ML' AND imagen_url = '/img_104.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-105' AND BINARY nombre = 'ALDACTONE-A 25 MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_105.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-106' AND BINARY nombre = 'ALENDRONATO 70 MG' AND BINARY presentacion <=> 'Caja x 4 Tabletas' AND imagen_url = '/img_106.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-107' AND BINARY nombre = 'ALERFORT' AND BINARY presentacion <=> 'Frasco x 120 ML' AND imagen_url = '/img_107.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-108' AND BINARY nombre = 'ALFADOM 250 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_108.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-109' AND BINARY nombre = 'ALIZAPRIDA 50 MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_109.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-110' AND BINARY nombre = 'ALPROSTADIL 20 MCG' AND BINARY presentacion <=> 'Caja x 1 Ampolla' AND imagen_url = '/img_110.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-111' AND BINARY nombre = 'ALTACEF 500 MG' AND BINARY presentacion <=> 'Caja x 10 Tabletas' AND imagen_url = '/img_111.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-112' AND BINARY nombre = 'AMBROXOL CLENBUTEROL JARABE' AND BINARY presentacion <=> 'Frasco x 120 ML' AND imagen_url = '/img_112.png';
UPDATE producto SET imagen_url = '/img_56.png' WHERE sku = 'PROD-TXT-113' AND BINARY nombre = 'AMIKACINA 500 MG/2ML' AND BINARY presentacion <=> 'Caja x 10 Ampollas' AND imagen_url = '/img_113.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-114' AND BINARY nombre = 'AMOXIDAL DUO 1 G' AND BINARY presentacion <=> 'Caja x 14 Tabletas' AND imagen_url = '/img_114.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-115' AND BINARY nombre = 'AMPICILINA + SULBACTAM 1.5 G' AND BINARY presentacion <=> 'Caja x 1 Frasco' AND imagen_url = '/img_115.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-116' AND BINARY nombre = 'ANALGAN 1 G' AND BINARY presentacion <=> 'Caja x 10 Tabletas' AND imagen_url = '/img_116.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-117' AND BINARY nombre = 'ANSAID 100 MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_117.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-118' AND BINARY nombre = 'APIDRA 100 UI/ML' AND BINARY presentacion <=> 'Pluma Precargada' AND imagen_url = '/img_118.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-119' AND BINARY nombre = 'APRONAX 275 MG' AND BINARY presentacion <=> 'Caja x 20 Tabletas' AND imagen_url = '/img_119.png';
UPDATE producto SET imagen_url = NULL WHERE sku = 'PROD-TXT-120' AND BINARY nombre = 'ARAVA 20 MG' AND BINARY presentacion <=> 'Caja x 30 Tabletas' AND imagen_url = '/img_120.png';

-- Fotos de envases cotejadas con el nombre, la concentración y la presentación del catálogo.
-- https://farmanselmo.com.ve/producto/principal/antiinfecciosos-en-general-par/aciclovir-crema-topica-5-porc-15gr-anglophama
UPDATE producto SET imagen_url = '/foto-prod-txt-005.webp' WHERE sku = 'PROD-TXT-005' AND BINARY nombre = 'ACICLOVIR 5% CREMA' AND BINARY presentacion = 'Tubo x 15 GR' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.rappi.com.co/p/adalat-oros-30-mg-comp-cj-x-30-58745
UPDATE producto SET imagen_url = '/foto-prod-txt-011.png' WHERE sku = 'PROD-TXT-011' AND BINARY nombre = 'ADALAT OROS 30MG' AND BINARY presentacion = 'Caja x 30 Comprimidos' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.rappi.com.co/p/aflarex-suspension-oftalmica-01-por-46914
UPDATE producto SET imagen_url = '/foto-prod-txt-013.webp' WHERE sku = 'PROD-TXT-013' AND BINARY nombre = 'AFLAREX 0.1% OFTALMICO' AND BINARY presentacion = 'Frasco x 5 ML' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.drogaspaguemenos.co/prescripcion-medica/alerfast-180-mgs-x-10-tabletas
UPDATE producto SET imagen_url = '/foto-prod-txt-017.png' WHERE sku = 'PROD-TXT-017' AND BINARY nombre = 'ALERFAST 180 MG' AND BINARY presentacion = 'Caja x 10 tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.carulla.com/androcur-tab-50-mg-oral-caj-20-un-101211753-mp/p
UPDATE producto SET imagen_url = '/foto-prod-txt-026.jpg' WHERE sku = 'PROD-TXT-026' AND BINARY nombre = 'ANDROCUR 50MG' AND BINARY presentacion = 'Caja x 20 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.fahorro.com/atorvastatina-20-mg-oral-30-tabletas-marca-del-ahorro.html
UPDATE producto SET imagen_url = '/foto-prod-txt-036.png' WHERE sku = 'PROD-TXT-036' AND BINARY nombre = 'ATORVASTATINA 20 MG' AND BINARY presentacion = 'Caja x 30 tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
UPDATE producto SET imagen_url = '/foto-prod-txt-036.png' WHERE sku = 'PROD-TXT-064' AND BINARY nombre = 'ATORVASTATINA 20 MG' AND BINARY presentacion = 'Caja x 30 tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.tudrogueriavirtual.com/amikacina-100-mg-2-ml-caja-x-1-amp-im-iv-vitalis/p
UPDATE producto SET imagen_url = '/foto-prod-txt-042.jpg' WHERE sku = 'PROD-TXT-042' AND BINARY nombre = 'AMIKACINA 100MG/2ML' AND BINARY presentacion = 'Caja x 1 Ampolla' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://insufarma.cl/producto/amikacina-500mg-2ml-x-100-ampollas/
UPDATE producto SET imagen_url = '/foto-prod-txt-043.webp' WHERE sku = 'PROD-TXT-043' AND BINARY nombre = 'AMIKACINA 500MG/2ML' AND BINARY presentacion = 'Caja x 100 Ampollas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.sams.com.mx/ip/amiodarona-200-mg-con-20-tabletas/000890807
UPDATE producto SET imagen_url = '/foto-prod-txt-045.jpg' WHERE sku = 'PROD-TXT-045' AND BINARY nombre = 'AMIODARONA 200 MG' AND BINARY presentacion = 'Caja x 20 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
UPDATE producto SET imagen_url = '/foto-prod-txt-045.jpg' WHERE sku = 'PROD-TXT-084' AND BINARY nombre = 'AMIODARONA 200 MG' AND BINARY presentacion = 'Caja x 20 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://drogassys.com/producto/25522
UPDATE producto SET imagen_url = '/foto-prod-txt-046.jpg' WHERE sku = 'PROD-TXT-046' AND BINARY nombre = 'AMITRIPTILINA 25 MG' AND BINARY presentacion = 'Caja x 30 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
UPDATE producto SET imagen_url = '/foto-prod-txt-046.jpg' WHERE sku = 'PROD-TXT-085' AND BINARY nombre = 'AMITRIPTILINA 25 MG' AND BINARY presentacion = 'Caja x 30 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://grupodyph.tiendada.com/product/PR-498572D3
UPDATE producto SET imagen_url = '/foto-prod-txt-048.jpg' WHERE sku = 'PROD-TXT-048' AND BINARY nombre = 'AMOXICILINA 125 MG/5ML' AND BINARY presentacion = 'Frasco x 60 ML' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.boticasperu.pe/tratamiento/infectologia/ampicilina_500_mg_capsulas_-_caja_100_un/11838.html
UPDATE producto SET imagen_url = '/foto-prod-txt-053.jpg' WHERE sku = 'PROD-TXT-053' AND BINARY nombre = 'AMPICILINA 500 MG' AND BINARY presentacion = 'Caja x 100 Cápsulas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
UPDATE producto SET imagen_url = '/foto-prod-txt-053.jpg' WHERE sku = 'PROD-TXT-089' AND BINARY nombre = 'AMPICILINA 500 MG' AND BINARY presentacion = 'Caja x 100 Cápsulas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.farmaexpress.com/apronax
UPDATE producto SET imagen_url = '/foto-prod-txt-054.jpg' WHERE sku = 'PROD-TXT-054' AND BINARY nombre = 'APRONAX 550 MG' AND BINARY presentacion = 'Caja x 60 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.promart.pe/alcohol-desinfectante-70-el-paramo-x-1-litro-99984076/p
UPDATE producto SET imagen_url = '/foto-prod-txt-069.jpg' WHERE sku = 'PROD-TXT-069' AND BINARY nombre = 'ALCOHOL 70%' AND BINARY presentacion = 'Botella x 1 L' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://farmaciaslider.pe/product/Algodon-Ckf-X-100G/56629129
UPDATE producto SET imagen_url = '/foto-prod-txt-070.jpg' WHERE sku = 'PROD-TXT-070' AND BINARY nombre = 'ALGODON' AND BINARY presentacion = 'Bolsa x 100 G' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.boticasperu.pe/botiquin/agua_oxigenada/agua_oxigenada_10_vol__-_frasco_120ml/16751.html
UPDATE producto SET imagen_url = '/foto-prod-txt-071.jpg' WHERE sku = 'PROD-TXT-071' AND BINARY nombre = 'AGUA OXIGENADA 10 VOL' AND BINARY presentacion = 'Botella x 120 ML' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://farmavitaldroguerias.com.co/inicio/100568-acetaminofen-500-mg-100-tbs-mp.html
UPDATE producto SET imagen_url = '/foto-prod-txt-073.jpg' WHERE sku = 'PROD-TXT-073' AND BINARY nombre = 'ACETAMINOFEN 500 MG' AND BINARY presentacion = 'Caja x 100 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.farmaceuticos.com/botplus/buscador-botplus-lite/medicamentos/aciclovir-sandoz-efg-800-mg-35-comprimidos/
UPDATE producto SET imagen_url = '/foto-prod-txt-074.jpg' WHERE sku = 'PROD-TXT-074' AND BINARY nombre = 'ACICLOVIR 800 MG' AND BINARY presentacion = 'Caja x 35 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.farmelhor.com.br/alivium-capsula-400mg-caixa-com-20-capsulas-moles-p923
UPDATE producto SET imagen_url = '/foto-prod-txt-078.webp' WHERE sku = 'PROD-TXT-078' AND BINARY nombre = 'ALIVIUM 400 MG' AND BINARY presentacion = 'Caja x 20 Cápsulas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.pharmainsa.com.ni/product-page/alopurinol-tabletas
UPDATE producto SET imagen_url = '/foto-prod-txt-079.png' WHERE sku = 'PROD-TXT-079' AND BINARY nombre = 'ALOPURINOL 300 MG' AND BINARY presentacion = 'Caja x 100 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.pharmalinkmx.com/product-page/alprazolam-0-5-mg-c-30-tab-lab-psicofarma
UPDATE producto SET imagen_url = '/foto-prod-txt-080.png' WHERE sku = 'PROD-TXT-080' AND BINARY nombre = 'ALPRAZOLAM 0.5 MG' AND BINARY presentacion = 'Caja x 30 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.probemedic.mx/amlodipino-5mg-de-30-tabletas.html
UPDATE producto SET imagen_url = '/foto-prod-txt-086.jpg' WHERE sku = 'PROD-TXT-086' AND BINARY nombre = 'AMLODIPINO 5 MG' AND BINARY presentacion = 'Caja x 30 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.superxtra.com/atenolol-tabletas-raven-caja-x-30-100-mg-7441031530334/p
UPDATE producto SET imagen_url = '/foto-prod-txt-092.png' WHERE sku = 'PROD-TXT-092' AND BINARY nombre = 'ATENOLOL 100 MG' AND BINARY presentacion = 'Caja x 30 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.axalotiene.com/atorvastatina-10-mg-caja-x-30-tabletas-eurofarma-7891317196417/p
UPDATE producto SET imagen_url = '/foto-prod-txt-093.jpg' WHERE sku = 'PROD-TXT-093' AND BINARY nombre = 'ATORVASTATINA 10 MG' AND BINARY presentacion = 'Caja x 30 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.drogaspaguemenos.co/genericos/azitromicina-500-mgs-x-3-tabletas-recubiertas-ag
UPDATE producto SET imagen_url = '/foto-prod-txt-094.jpg' WHERE sku = 'PROD-TXT-094' AND BINARY nombre = 'AZITROMICINA 500 MG' AND BINARY presentacion = 'Caja x 3 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.ortopedicosfuturo.com/n-acetilcisteina-polvo-600mg-sobx10-mk-83000190/p
UPDATE producto SET imagen_url = '/foto-prod-txt-096.jpg' WHERE sku = 'PROD-TXT-096' AND BINARY nombre = 'ACETILCISTEINA 600 MG' AND BINARY presentacion = 'Caja x 10 Sobres' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://drogaspaguemenos.co/genericos/acido-alendronico-70-mg-x-4-tabletas-mk
UPDATE producto SET imagen_url = '/foto-prod-txt-097.png' WHERE sku = 'PROD-TXT-097' AND BINARY nombre = 'ACIDO ALENDRONICO 70 MG' AND BINARY presentacion = 'Caja x 4 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
UPDATE producto SET imagen_url = '/foto-prod-txt-097.png' WHERE sku = 'PROD-TXT-106' AND BINARY nombre = 'ALENDRONATO 70 MG' AND BINARY presentacion = 'Caja x 4 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.farmatodo.com.ar/producto/300049105-dexo-acido-ursodeoxicolico-300-mg-casasco-caja-x-20-comprimidos
UPDATE producto SET imagen_url = '/foto-prod-txt-099.png' WHERE sku = 'PROD-TXT-099' AND BINARY nombre = 'ACIDO URSODEOXICOLICO 300 MG' AND BINARY presentacion = 'Caja x 20 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.probemedic.mx/actron-600-mg-10-capsulas.html
UPDATE producto SET imagen_url = '/foto-prod-txt-101.jpg' WHERE sku = 'PROD-TXT-101' AND BINARY nombre = 'ACTRON 600 MG' AND BINARY presentacion = 'Caja x 10 Cápsulas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.medicamentosplm.com/colombia/Home/productos/agrastat.solucion.inyectable/3023/101/80809/162
UPDATE producto SET imagen_url = '/foto-prod-txt-104.png' WHERE sku = 'PROD-TXT-104' AND BINARY nombre = 'AGRASTAT 0.25 MG/ML' AND BINARY presentacion = 'Frasco x 50 ML' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://affordablemeds.co.ke/product/altacef-tabs-500mg-10s-tPK9M8
UPDATE producto SET imagen_url = '/foto-prod-txt-111.webp' WHERE sku = 'PROD-TXT-111' AND BINARY nombre = 'ALTACEF 500 MG' AND BINARY presentacion = 'Caja x 10 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.farmacialabomba.com/detalle-producto/AMBROXOL-CLEMBUTEROL-CALOX-JARABE-120ML-9136819
UPDATE producto SET imagen_url = '/foto-prod-txt-112.png' WHERE sku = 'PROD-TXT-112' AND BINARY nombre = 'AMBROXOL CLENBUTEROL JARABE' AND BINARY presentacion = 'Frasco x 120 ML' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://farmanselmo.com.ve/producto/farmacia-1/cuidado-del-sistema-nervioso/ampicilina-sulbactan-1-5-gr-x-1amp-kmplus
UPDATE producto SET imagen_url = '/foto-prod-txt-115.webp' WHERE sku = 'PROD-TXT-115' AND BINARY nombre = 'AMPICILINA + SULBACTAM 1.5 G' AND BINARY presentacion = 'Caja x 1 Frasco' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://inkafarma.pe/producto/apidra-insulina-100-ui-ml-solucion-inyectable/426856
UPDATE producto SET imagen_url = '/foto-prod-txt-118.jpg' WHERE sku = 'PROD-TXT-118' AND BINARY nombre = 'APIDRA 100 UI/ML' AND BINARY presentacion = 'Pluma Precargada' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.farmaciasmedicity.com/apronax-tabletas-caja-con-20-unidades/p
UPDATE producto SET imagen_url = '/foto-prod-txt-119.jpg' WHERE sku = 'PROD-TXT-119' AND BINARY nombre = 'APRONAX 275 MG' AND BINARY presentacion = 'Caja x 20 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.farmaciauniversal.com/arava-20-mg-tabletas-caja-30-und/p
UPDATE producto SET imagen_url = '/foto-prod-txt-120.jpg' WHERE sku = 'PROD-TXT-120' AND BINARY nombre = 'ARAVA 20 MG' AND BINARY presentacion = 'Caja x 30 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;

-- Segunda revisión de fotos de envases del catálogo.
-- https://farmaciameki.cl/producto/pause-500-mg-emcure-cenabast
UPDATE producto SET imagen_url = '/foto-prod-txt-008.jpg' WHERE sku = 'PROD-TXT-008' AND BINARY nombre = 'ACIDO TRANEXAMICO 500 MG' AND BINARY presentacion = 'Caja x 20 tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.claroshop.com/producto/15473413/atarax-hidroxizina-10-mg-con-30-tabletas
UPDATE producto SET imagen_url = '/foto-prod-txt-033.jpg' WHERE sku = 'PROD-TXT-033' AND BINARY nombre = 'ATARAX 10 MG' AND BINARY presentacion = 'Caja x 30 tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.pharmozlaboratorios.com/?product=azitrin-suspension
UPDATE producto SET imagen_url = '/foto-prod-txt-038.jpg' WHERE sku = 'PROD-TXT-038' AND BINARY nombre = 'AZITRIN 200MG/5ML JBE' AND BINARY presentacion = 'Frasco x 15 ML' AND NULLIF(TRIM(imagen_url), '') IS NULL;
UPDATE producto SET imagen_url = '/foto-prod-txt-038.jpg' WHERE sku = 'PROD-TXT-066' AND BINARY nombre = 'AZITRIN 200MG/5ML JBE' AND BINARY presentacion = 'Frasco x 15 ML' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.shop-apotheke.com/arzneimittel/3201957/ambroxol-30-tab-1a-pharma.htm
UPDATE producto SET imagen_url = '/foto-prod-txt-041.jpg' WHERE sku = 'PROD-TXT-041' AND BINARY nombre = 'AMBROXOL 30 MG' AND BINARY presentacion = 'Caja x 100 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.farmaciaslider.pe/product/ZENTEL-400mg-x-50-TABLETAS/16979429
UPDATE producto SET imagen_url = '/foto-prod-txt-076.png' WHERE sku = 'PROD-TXT-076' AND BINARY nombre = 'ALBENDAZOL 400 MG' AND BINARY presentacion = 'Caja x 50 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://cliniguia.com/bulas-de-remedios/aparelho-respiratorio/broncodilatador/aminofilina-100mg-20-comprimidos-7896112110347/
UPDATE producto SET imagen_url = '/foto-prod-txt-083.jpg' WHERE sku = 'PROD-TXT-083' AND BINARY nombre = 'AMINOFILINA 100 MG' AND BINARY presentacion = 'Caja x 20 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://boticaharika.com/producto/2399
UPDATE producto SET imagen_url = '/foto-prod-txt-090.jpg' WHERE sku = 'PROD-TXT-090' AND BINARY nombre = 'ANTALGINA 500 MG' AND BINARY presentacion = 'Caja x 100 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.medshop.com.au/products/cc-adacel-vial-0-5ml-pfs
UPDATE producto SET imagen_url = '/foto-prod-txt-102.jpg' WHERE sku = 'PROD-TXT-102' AND BINARY nombre = 'ADACEL' AND BINARY presentacion = 'Jeringa Prellenada' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.laqfagal.com/product/adrenil/
UPDATE producto SET imagen_url = '/foto-prod-txt-103.png' WHERE sku = 'PROD-TXT-103' AND BINARY nombre = 'ADRENALINA 1 MG/ML' AND BINARY presentacion = 'Caja x 100 Ampollas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://www.farmatodo.com.ar/producto/300041453-aldactone-espironolactona-25-mg-pfizer-caja-x-20-comprimidos
UPDATE producto SET imagen_url = '/foto-prod-txt-105.png' WHERE sku = 'PROD-TXT-105' AND BINARY nombre = 'ALDACTONE-A 25 MG' AND BINARY presentacion = 'Caja x 20 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://drogueriascomfenalco.com/sisprad-50mg
UPDATE producto SET imagen_url = '/foto-prod-txt-109.png' WHERE sku = 'PROD-TXT-109' AND BINARY nombre = 'ALIZAPRIDA 50 MG' AND BINARY presentacion = 'Caja x 20 Tabletas' AND NULLIF(TRIM(imagen_url), '') IS NULL;
-- https://vitau.mx/caverject-20mcg-caja-con-1-frasco-ampula-9883
UPDATE producto SET imagen_url = '/foto-prod-txt-110.jpg' WHERE sku = 'PROD-TXT-110' AND BINARY nombre = 'ALPROSTADIL 20 MCG' AND BINARY presentacion = 'Caja x 1 Ampolla' AND NULLIF(TRIM(imagen_url), '') IS NULL;
