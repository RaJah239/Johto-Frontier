; Cries ported from other repos (see tools/port_pokemon.py)

Cry_Budew:
	channel_count 3
	channel 5, Cry_Budew_Ch5
	channel 6, Cry_Budew_Ch6
	channel 8, Cry_Budew_Ch8

Cry_Budew_Ch5:
	duty_cycle 2
	square_note 1, 11, 8, 1914
	square_note 1, 13, 8, 1914
	square_note 1, 12, 8, 1972
	square_note 1, 13, 8, 1972
	duty_cycle 0
	square_note 1, 13, 8, 1926
	duty_cycle 3
	square_note 1, 11, 8, 1926
	square_note 1, 9, 8, 1952
	duty_cycle 2
	square_note 1, 9, 8, 1956
	square_note 1, 11, 8, 1956
	duty_cycle 1
	square_note 1, 10, 8, 1946
	square_note 1, 9, 8, 1946
	duty_cycle 2
	square_note 1, 2, 8, 1312
	duty_cycle 1
	square_note 1, 2, 8, 1965
	duty_cycle 2
	square_note 1, 4, 8, 1960
	square_note 1, 5, 8, 1949
	square_note 1, 3, 8, 1937
.loop
	square_note 1, 0, 8, 0
	sound_loop 8, .loop
	duty_cycle 0
	square_note 1, 2, 8, 1917
	square_note 1, 3, 8, 1910
	duty_cycle 2
	square_note 1, 4, 8, 1970
	square_note 1, 5, 8, 1960
	sound_ret

Cry_Budew_Ch6:
	sound_call Cry_Budew_2080
	duty_cycle 2
	square_note 1, 4, 8, 1914
	duty_cycle 3
	square_note 1, 6, 8, 1974
	duty_cycle 2
	square_note 1, 9, 8, 1927
	square_note 1, 5, 8, 1955
	sound_call Cry_Budew_2080
	duty_cycle 3
	square_note 1, 4, 8, 1946
	duty_cycle 0
	square_note 1, 3, 8, 1918
	duty_cycle 3
	square_note 1, 6, 8, 1915
	duty_cycle 0
	square_note 1, 1, 8, 1907
	sound_call Cry_Budew_2080
	duty_cycle 2
	square_note 1, 3, 8, 1938
.loop
	square_note 1, 0, 8, 0
	sound_loop 9, .loop
	duty_cycle 0
	square_note 1, 1, 8, 1851
	square_note 1, 2, 8, 1841
	duty_cycle 2
	square_note 1, 2, 8, 1961
	duty_cycle 3
	square_note 1, 2, 8, 1969
	sound_ret

Cry_Budew_Ch8:
	noise_note 1, 5, 8, 44
.loop3
	noise_note 1, 4, 8, 44
	sound_loop 3, .loop3
	noise_note 1, 5, 8, 44
	noise_note 1, 6, 8, 44
	noise_note 1, 1, 8, 44
	noise_note 1, 2, 8, 44
	noise_note 1, 3, 8, 44
	noise_note 1, 3, 8, 44
	noise_note 1, 4, 8, 44
	noise_note 1, 1, 8, 44
.loop2
	noise_note 1, 0, 8, 44
	sound_loop 3, .loop2
	noise_note 1, 1, 8, 44
.loop
	noise_note 1, 0, 8, 44
	sound_loop 12, .loop
	sound_ret

Cry_Budew_2080:
	square_note 1, 0, 8, 0
	square_note 1, 0, 8, 0
	sound_ret

Cry_Regirock:
	channel_count 3
	channel 5, Cry_Regirock_Ch5
	channel 6, Cry_Regirock_Ch6
	channel 8, Cry_Regirock_Ch8

Cry_Regirock_Ch5:
	duty_cycle 3
	square_note 0, 13, 8, 1098
	duty_cycle 1
	square_note 0, 13, 8, 1055
	duty_cycle 2
	square_note 0, 13, 8, 1497
	square_note 0, 13, 8, 1229
	duty_cycle 1
	square_note 0, 13, 8, 1229
	duty_cycle 2
	square_note 0, 13, 8, 1528
	duty_cycle 0
	square_note 0, 13, 8, 1524
	duty_cycle 2
	square_note 0, 13, 8, 1580
	square_note 0, 13, 8, 1656
	duty_cycle 0
	square_note 0, 13, 8, 1555
	duty_cycle 2
	square_note 0, 13, 8, 1651
	square_note 0, 13, 8, 1524
	square_note 0, 13, 8, 410
	duty_cycle 1
	square_note 0, 13, 8, 488
	duty_cycle 2
	square_note 0, 13, 8, 1656
	square_note 0, 13, 8, 1653
	square_note 0, 13, 8, 1671
	duty_cycle 1
	square_note 0, 13, 8, 1229
	square_note 0, 13, 8, 1197
	square_note 0, 13, 8, 1239
	duty_cycle 2
	square_note 0, 13, 8, 1430
	square_note 0, 13, 8, 1312
	square_note 0, 13, 8, 410
	square_note 0, 13, 8, 1286
	duty_cycle 1
	square_note 0, 13, 8, 1040
	duty_cycle 2
	square_note 0, 13, 8, 1393
	duty_cycle 1
	square_note 0, 13, 8, 1070
	square_note 0, 12, 8, 1295
	duty_cycle 0
	square_note 0, 13, 8, 1641
	square_note 0, 13, 8, 488
	square_note 0, 10, 8, 410
	duty_cycle 2
	square_note 0, 13, 8, 488
	duty_cycle 1
	square_note 0, 13, 8, 524
	duty_cycle 2
	square_note 0, 13, 8, 1544
	duty_cycle 1
	square_note 0, 13, 8, 410
	square_note 0, 13, 8, 1186
	square_note 0, 13, 8, 410
	duty_cycle 2
	square_note 0, 13, 8, 1511
	square_note 0, 13, 8, 1939
	duty_cycle 1
	square_note 0, 13, 8, 1162
	duty_cycle 2
	square_note 0, 13, 8, 1229
	duty_cycle 1
	square_note 0, 13, 8, 410
	duty_cycle 2
	square_note 0, 13, 8, 1605
	duty_cycle 0
	square_note 0, 13, 8, 1478
	duty_cycle 2
	square_note 0, 13, 8, 1605
	square_note 0, 13, 8, 1943
	square_note 0, 13, 8, 1620
	duty_cycle 1
	square_note 0, 13, 8, 1112
	duty_cycle 0
	square_note 0, 13, 8, 1125
	square_note 0, 13, 8, 1084
	duty_cycle 3
	square_note 0, 13, 8, 410
	duty_cycle 2
	square_note 0, 13, 8, 1358
	square_note 0, 11, 8, 1351
	square_note 0, 13, 8, 1336
	square_note 0, 13, 8, 1268
	square_note 0, 13, 8, 1138
	duty_cycle 1
	square_note 0, 13, 8, 410
	duty_cycle 2
	square_note 0, 13, 8, 410
	square_note 0, 13, 8, 450
	duty_cycle 1
	square_note 0, 13, 8, 410
	square_note 0, 12, 8, 410
	duty_cycle 2
	square_note 0, 12, 8, 1268
	duty_cycle 1
	square_note 0, 11, 8, 856
	duty_cycle 2
	square_note 0, 9, 8, 1186
	duty_cycle 0
	square_note 0, 6, 8, 1393
	duty_cycle 3
	square_note 0, 6, 8, 956
	duty_cycle 1
	square_note 0, 10, 8, 1424
	duty_cycle 2
	square_note 0, 11, 8, 1586
	square_note 0, 7, 8, 1590
	duty_cycle 0
	square_note 0, 10, 8, 1162
	duty_cycle 2
	square_note 0, 5, 8, 592
	duty_cycle 1
	square_note 0, 4, 8, 974
	square_note 0, 7, 8, 524
	duty_cycle 2
	square_note 0, 5, 8, 1790
	duty_cycle 1
	square_note 0, 5, 8, 1794
	duty_cycle 2
	square_note 0, 4, 8, 1793
	duty_cycle 0
	square_note 0, 5, 8, 737
	duty_cycle 2
	square_note 0, 10, 8, 488
	square_note 0, 6, 8, 488
	square_note 0, 8, 8, 410
	square_note 0, 7, 8, 488
	duty_cycle 3
	square_note 0, 6, 8, 1150
	duty_cycle 2
	square_note 0, 6, 8, 1112
	square_note 0, 5, 8, 1412
	square_note 0, 4, 8, 1229
	duty_cycle 1
	square_note 0, 2, 8, 683
.loop
	square_note 0, 0, 8, 0
	sound_loop 4, .loop
	sound_ret

Cry_Regirock_Ch6:
	duty_cycle 2
	square_note 0, 6, 8, 1418
	square_note 0, 6, 8, 1493
	square_note 0, 7, 8, 1555
	square_note 0, 8, 8, 1515
	square_note 0, 6, 8, 1463
	square_note 0, 0, 8, 0
	square_note 0, 6, 8, 1458
	duty_cycle 3
	square_note 0, 6, 8, 1528
	duty_cycle 2
	square_note 0, 7, 8, 1452
	square_note 0, 6, 8, 1605
	duty_cycle 0
	square_note 0, 8, 8, 1336
	duty_cycle 2
	square_note 0, 6, 8, 1458
	square_note 0, 8, 8, 1441
	square_note 0, 5, 8, 1555
	square_note 0, 6, 8, 1473
	duty_cycle 3
	square_note 0, 6, 8, 1483
	square_note 0, 6, 8, 1502
	duty_cycle 2
	square_note 0, 8, 8, 1674
	square_note 0, 7, 8, 1658
	duty_cycle 0
	square_note 0, 6, 8, 1676
	square_note 0, 6, 8, 1596
	duty_cycle 2
	square_note 0, 7, 8, 1611
	square_note 0, 7, 8, 1599
	duty_cycle 0
	square_note 0, 6, 8, 1617
	duty_cycle 3
	square_note 0, 6, 8, 1478
	duty_cycle 2
	square_note 0, 6, 8, 1286
	square_note 0, 7, 8, 1502
	square_note 0, 5, 8, 1399
	square_note 0, 6, 8, 1320
	duty_cycle 0
	square_note 0, 6, 8, 1638
	square_note 0, 6, 8, 1665
	duty_cycle 2
	square_note 0, 5, 8, 1563
	square_note 0, 6, 8, 1566
	duty_cycle 3
	square_note 0, 6, 8, 1844
	duty_cycle 2
	square_note 0, 7, 8, 1943
	square_note 0, 5, 8, 1943
	square_note 0, 5, 8, 1933
	square_note 0, 6, 8, 1929
	square_note 0, 7, 8, 1928
	square_note 0, 7, 8, 1940
	square_note 0, 0, 8, 0
	square_note 0, 6, 8, 1931
	square_note 0, 5, 8, 1931
	square_note 0, 7, 8, 1943
	square_note 0, 5, 8, 1931
	square_note 0, 6, 8, 1932
	duty_cycle 0
	square_note 0, 6, 8, 1809
	square_note 0, 0, 8, 0
	duty_cycle 3
	square_note 0, 6, 8, 1804
	duty_cycle 2
	square_note 0, 6, 8, 1802
	square_note 0, 7, 8, 1800
	duty_cycle 3
	square_note 0, 7, 8, 1447
	square_note 0, 6, 8, 1441
	square_note 0, 6, 8, 1430
	duty_cycle 2
	square_note 0, 6, 8, 1379
	square_note 0, 6, 8, 1286
	square_note 0, 0, 8, 0
	square_note 0, 0, 8, 0
	square_note 0, 4, 8, 1583
	duty_cycle 0
	square_note 0, 5, 8, 1515
	duty_cycle 2
	square_note 0, 6, 8, 1351
	square_note 0, 0, 8, 0
	square_note 0, 6, 8, 1286
	duty_cycle 3
	square_note 0, 4, 8, 1452
	duty_cycle 2
	square_note 0, 3, 8, 1473
	duty_cycle 3
	square_note 0, 3, 8, 1586
	duty_cycle 1
	square_note 0, 5, 8, 1614
	duty_cycle 2
	square_note 0, 6, 8, 1631
	duty_cycle 0
	square_note 0, 3, 8, 1678
	duty_cycle 2
	square_note 0, 6, 8, 1559
	square_note 0, 2, 8, 1816
	duty_cycle 3
	square_note 0, 2, 8, 1831
	square_note 0, 4, 8, 1827
	duty_cycle 2
	square_note 0, 2, 8, 1833
	square_note 0, 2, 8, 1830
	square_note 0, 2, 8, 1835
	square_note 0, 3, 8, 1791
.loop
	square_note 0, 0, 8, 0
	sound_loop 4, .loop
	square_note 0, 2, 8, 1779
	duty_cycle 1
	square_note 0, 2, 8, 1776
	duty_cycle 2
	square_note 0, 2, 8, 1929
	square_note 0, 2, 8, 1932
	square_note 0, 1, 8, 1929
.loop2
	square_note 0, 0, 8, 0
	sound_loop 4, .loop2
	sound_ret

Cry_Regirock_Ch8:
.loop
	noise_note 0, 1, 8, 75
	sound_loop 12, .loop
.loop2
	noise_note 0, 0, 8, 75
	sound_loop 7, .loop2
.loop3
	noise_note 0, 1, 8, 75
	sound_loop 11, .loop3
	noise_note 0, 0, 8, 75
.loop4
	noise_note 0, 0, 8, 75
	noise_note 0, 1, 8, 75
	sound_loop 2, .loop4
.loop5
	noise_note 0, 0, 8, 75
	sound_loop 6, .loop5
.loop6
	noise_note 0, 1, 8, 75
	sound_loop 3, .loop6
	noise_note 0, 2, 8, 75
	noise_note 0, 1, 8, 75
.loop7
	noise_note 0, 0, 8, 75
	sound_loop 3, .loop7
	noise_note 0, 1, 8, 75
.loop8
	noise_note 0, 0, 8, 75
	sound_loop 3, .loop8
.loop9
	noise_note 0, 1, 8, 75
	sound_loop 9, .loop9
	noise_note 0, 2, 8, 75
.loop10
	noise_note 0, 1, 8, 75
	sound_loop 7, .loop10
	noise_note 0, 0, 8, 75
	noise_note 0, 1, 8, 75
.loop11
	noise_note 0, 0, 8, 75
	sound_loop 8, .loop11
.loop12
	noise_note 0, 1, 8, 75
	noise_note 0, 0, 8, 75
	sound_loop 2, .loop12
.loop13
	noise_note 0, 0, 8, 75
	sound_loop 5, .loop13
	sound_ret

Cry_Regice:
	channel_count 3
	channel 5, Cry_Regice_Ch5
	channel 6, Cry_Regice_Ch6
	channel 8, Cry_Regice_Ch8

Cry_Regice_Ch5:
	duty_cycle 2
	square_note 1, 13, 8, 1798
	square_note 1, 13, 8, 1791
	square_note 1, 13, 8, 1814
	square_note 1, 13, 8, 1811
	duty_cycle 0
	square_note 1, 13, 8, 1771
	duty_cycle 2
	square_note 1, 13, 8, 1774
	square_note 1, 13, 8, 1803
	square_note 1, 13, 8, 1803
	square_note 1, 13, 8, 1638
	square_note 1, 13, 8, 1782
	square_note 1, 13, 8, 1730
	square_note 1, 13, 8, 1743
	square_note 1, 13, 8, 1684
	square_note 1, 13, 8, 1684
	square_note 1, 13, 8, 1705
	square_note 1, 13, 8, 1717
	duty_cycle 0
	square_note 1, 13, 8, 1910
	duty_cycle 2
	square_note 1, 13, 8, 1660
	square_note 1, 13, 8, 1676
	square_note 1, 13, 8, 1680
	square_note 1, 13, 8, 1682
	square_note 1, 13, 8, 1674
	square_note 1, 13, 8, 1674
	square_note 1, 12, 8, 1674
	square_note 1, 10, 8, 1686
	duty_cycle 0
	square_note 1, 8, 8, 1927
	duty_cycle 2
	square_note 1, 8, 8, 1927
	square_note 1, 11, 8, 1646
	square_note 1, 9, 8, 1662
	square_note 1, 11, 8, 1665
	square_note 1, 13, 8, 1686
	square_note 1, 10, 8, 1688
	square_note 1, 7, 8, 1911
	square_note 1, 9, 8, 1911
	square_note 1, 5, 8, 1633
	square_note 1, 4, 8, 1641
	square_note 1, 3, 8, 1641
	square_note 1, 3, 8, 1909
	duty_cycle 1
	square_note 1, 3, 8, 1320
	duty_cycle 2
	square_note 1, 3, 8, 1674
	square_note 1, 3, 8, 1676
	square_note 1, 3, 8, 1643
	square_note 1, 1, 8, 1641
	square_note 1, 0, 8, 0
	square_note 1, 0, 8, 0
	square_note 0, 0, 8, 0
	sound_ret

Cry_Regice_Ch6:
	duty_cycle 2
	square_note 1, 6, 8, 1829
	square_note 1, 8, 8, 1818
	square_note 1, 8, 8, 1785
	square_note 1, 9, 8, 1771
	duty_cycle 0
	square_note 1, 9, 8, 1811
	duty_cycle 3
	square_note 1, 9, 8, 1811
	duty_cycle 2
	square_note 1, 8, 8, 1737
	square_note 1, 10, 8, 1742
	square_note 1, 9, 8, 1745
	square_note 1, 7, 8, 1731
	square_note 1, 8, 8, 1783
	square_note 1, 5, 8, 1789
	duty_cycle 3
	square_note 1, 9, 8, 1789
	duty_cycle 0
	square_note 1, 7, 8, 1789
	square_note 1, 9, 8, 1866
	duty_cycle 3
	square_note 1, 6, 8, 1865
	duty_cycle 0
	square_note 1, 9, 8, 1864
	square_note 1, 7, 8, 1904
	square_note 1, 10, 8, 1903
	square_note 1, 7, 8, 1827
	square_note 1, 5, 8, 1840
	square_note 1, 9, 8, 1841
	square_note 1, 8, 8, 1841
	square_note 1, 0, 8, 0
	square_note 1, 6, 8, 1892
	square_note 1, 4, 8, 1913
	duty_cycle 2
	square_note 1, 4, 8, 1914
	square_note 1, 0, 8, 0
	duty_cycle 0
	square_note 1, 6, 8, 1922
	square_note 1, 6, 8, 1923
	square_note 1, 6, 8, 1918
	square_note 1, 5, 8, 1918
	square_note 1, 4, 8, 1869
	square_note 1, 4, 8, 1870
	duty_cycle 2
	square_note 1, 4, 8, 1911
	duty_cycle 3
	square_note 1, 2, 8, 1923
	duty_cycle 0
	square_note 1, 2, 8, 1913
	square_note 1, 1, 8, 1890
	duty_cycle 2
	square_note 1, 2, 8, 1909
	square_note 1, 2, 8, 1912
	duty_cycle 0
	square_note 1, 1, 8, 1912
.loop
	square_note 1, 0, 8, 0
	sound_loop 4, .loop
	square_note 0, 0, 8, 0
	sound_ret

Cry_Regice_Ch8:
	noise_note 1, 3, 8, 75
	noise_note 1, 3, 8, 75
.loop
	noise_note 1, 2, 8, 75
	noise_note 1, 1, 8, 75
	sound_loop 2, .loop
	noise_note 1, 1, 8, 75
.loop2
	noise_note 1, 2, 8, 75
	sound_loop 7, .loop2
	noise_note 1, 3, 8, 75
	noise_note 1, 2, 8, 75
	noise_note 1, 3, 8, 75
	noise_note 1, 4, 8, 75
	noise_note 1, 1, 8, 75
	noise_note 1, 1, 8, 75
	noise_note 1, 2, 8, 75
.loop3
	noise_note 1, 3, 8, 75
	sound_loop 4, .loop3
.loop4
	noise_note 1, 2, 8, 75
	sound_loop 4, .loop4
	noise_note 1, 1, 8, 75
	noise_note 1, 0, 8, 75
	noise_note 1, 1, 8, 75
.loop5
	noise_note 1, 2, 8, 75
	sound_loop 4, .loop5
	noise_note 1, 0, 8, 75
	noise_note 1, 1, 8, 75
	noise_note 1, 0, 8, 75
.loop6
	noise_note 1, 1, 8, 75
	sound_loop 4, .loop6
	noise_note 1, 0, 8, 75
	noise_note 1, 0, 8, 75
	noise_note 0, 0, 8, 75
	sound_ret

Cry_Registeel:
	channel_count 3
	channel 5, Cry_Registeel_Ch5
	channel 6, Cry_Registeel_Ch6
	channel 8, Cry_Registeel_Ch8

Cry_Registeel_Ch5:
	duty_cycle 2
	square_note 1, 11, 8, 1794
	duty_cycle 1
	square_note 1, 13, 8, 1770
	duty_cycle 0
	square_note 1, 13, 8, 1740
	duty_cycle 2
	square_note 1, 13, 8, 1771
	duty_cycle 1
	square_note 1, 13, 8, 1771
	duty_cycle 0
	square_note 1, 13, 8, 1771
	square_note 1, 8, 8, 1898
	duty_cycle 2
	square_note 1, 13, 8, 1889
	square_note 1, 13, 8, 1880
	duty_cycle 0
	square_note 1, 13, 8, 1876
	duty_cycle 2
	square_note 1, 13, 8, 1884
	duty_cycle 0
	square_note 1, 13, 8, 1832
	square_note 1, 13, 8, 1865
	duty_cycle 2
	square_note 1, 13, 8, 1876
	duty_cycle 0
	square_note 1, 10, 8, 1696
	duty_cycle 2
	square_note 1, 9, 8, 1931
	square_note 1, 13, 8, 1929
	square_note 1, 13, 8, 1929
	square_note 1, 13, 8, 1430
	square_note 1, 13, 8, 1186
	duty_cycle 3
	square_note 1, 13, 8, 1924
	duty_cycle 2
	square_note 1, 13, 8, 1922
	square_note 1, 13, 8, 1923
	square_note 1, 8, 8, 1936
	duty_cycle 1
	square_note 1, 9, 8, 1954
	duty_cycle 2
	square_note 1, 11, 8, 1953
	duty_cycle 1
	square_note 1, 13, 8, 1950
	duty_cycle 2
	square_note 1, 11, 8, 1950
	duty_cycle 0
	square_note 1, 10, 8, 1927
	duty_cycle 1
	square_note 1, 8, 8, 1070
	duty_cycle 0
	square_note 1, 6, 8, 1174
	duty_cycle 1
	square_note 1, 3, 8, 1717
	duty_cycle 3
	square_note 0, 2, 8, 1125
	sound_ret

Cry_Registeel_Ch6:
	duty_cycle 0
	square_note 1, 4, 8, 1861
	square_note 1, 5, 8, 1860
	square_note 1, 6, 8, 1862
	square_note 1, 4, 8, 1880
	square_note 1, 5, 8, 1864
	square_note 1, 7, 8, 1817
	duty_cycle 2
	square_note 1, 4, 8, 1821
	duty_cycle 3
	square_note 1, 5, 8, 1801
	duty_cycle 1
	square_note 1, 5, 8, 1838
	duty_cycle 0
	square_note 1, 6, 8, 1834
	square_note 1, 6, 8, 1863
	duty_cycle 2
	square_note 1, 7, 8, 1877
	duty_cycle 0
	square_note 1, 5, 8, 1911
	square_note 1, 5, 8, 1946
	square_note 1, 4, 8, 1959
	duty_cycle 3
	square_note 1, 5, 8, 1954
	duty_cycle 0
	square_note 1, 4, 8, 1965
	square_note 1, 4, 8, 1964
	square_note 1, 7, 8, 1964
	square_note 1, 6, 8, 1964
	square_note 1, 5, 8, 1941
	duty_cycle 3
	square_note 1, 4, 8, 1948
	duty_cycle 0
	square_note 1, 6, 8, 1964
	duty_cycle 2
	square_note 1, 4, 8, 1945
	duty_cycle 3
	square_note 1, 4, 8, 1941
	duty_cycle 0
	square_note 1, 4, 8, 1929
	square_note 1, 4, 8, 1931
	square_note 1, 4, 8, 1907
	duty_cycle 3
	square_note 1, 5, 8, 1947
	duty_cycle 2
	square_note 1, 4, 8, 1946
	duty_cycle 3
	square_note 1, 4, 8, 1950
	duty_cycle 0
	square_note 1, 1, 8, 1929
	duty_cycle 3
	square_note 0, 1, 8, 1916
	sound_ret

Cry_Registeel_Ch8:
	sound_call Cry_Registeel_loop
	noise_note 1, 9, 8, 75
	sound_call Cry_Registeel_loop
	noise_note 1, 15, 8, 75
	noise_note 1, 11, 8, 75
	noise_note 1, 11, 8, 75
	sound_call Cry_Registeel_loop
	noise_note 1, 9, 8, 75
	noise_note 1, 11, 8, 75
.loop
	noise_note 1, 15, 8, 75
	sound_loop 3, .loop
	noise_note 1, 11, 8, 75
	noise_note 1, 9, 8, 75
	noise_note 1, 9, 8, 75
	noise_note 1, 3, 8, 75
	noise_note 0, 3, 8, 75
	sound_ret

Cry_Registeel_loop:
.loop
	noise_note 1, 15, 8, 75
	sound_loop 6, .loop
	sound_ret

Cry_Regieleki:
	channel_count 3
	channel 5, Cry_Regieleki_Ch5
	channel 6, Cry_Regieleki_Ch6
	channel 8, Cry_Regieleki_Ch8

Cry_Regieleki_Ch5:
	duty_cycle 2
	square_note 1, 3, 8, 1286
	square_note 1, 7, 8, 1186
	duty_cycle 3
	square_note 1, 10, 8, 991
	duty_cycle 2
	square_note 1, 13, 8, 1174
	square_note 1, 11, 8, 1715
	duty_cycle 0
	square_note 1, 12, 8, 1138
	duty_cycle 1
	square_note 1, 13, 8, 1506
	duty_cycle 0
	square_note 1, 11, 8, 1532
	duty_cycle 2
	square_note 1, 12, 8, 1710
	duty_cycle 1
	square_note 1, 9, 8, 1488
	duty_cycle 3
	square_note 1, 12, 8, 1643
	duty_cycle 2
	square_note 1, 12, 8, 1573
	square_note 1, 11, 8, 1573
	duty_cycle 1
	square_note 1, 8, 8, 1573
	duty_cycle 2
	square_note 1, 9, 8, 1573
	square_note 1, 13, 8, 1336
	square_note 1, 11, 8, 1328
	duty_cycle 3
	square_note 1, 13, 8, 1328
	duty_cycle 2
	square_note 1, 13, 8, 1328
	square_note 1, 13, 8, 1343
	duty_cycle 0
	square_note 1, 12, 8, 1339
	duty_cycle 2
	square_note 1, 13, 8, 1336
	square_note 1, 12, 8, 1365
	square_note 1, 11, 8, 1365
	square_note 1, 13, 8, 1393
	duty_cycle 1
	square_note 1, 10, 8, 1424
	duty_cycle 2
	square_note 1, 12, 8, 1667
	square_note 1, 11, 8, 1365
	duty_cycle 0
	square_note 1, 11, 8, 1468
	duty_cycle 2
	square_note 1, 10, 8, 1412
	square_note 1, 8, 8, 1418
	square_note 1, 4, 8, 1570
	duty_cycle 1
	square_note 1, 3, 8, 1580
	duty_cycle 2
	square_note 1, 2, 8, 1418
.loop
	square_note 1, 0, 8, 0
	sound_loop 9, .loop
	sound_ret

Cry_Regieleki_Ch6:
	square_note 1, 0, 8, 0
	duty_cycle 2
	square_note 1, 4, 8, 1875
	square_note 1, 7, 8, 1874
	square_note 1, 7, 8, 1858
	square_note 1, 8, 8, 1782
	square_note 1, 6, 8, 1722
	square_note 1, 7, 8, 1719
	square_note 1, 8, 8, 1708
	duty_cycle 3
	square_note 1, 6, 8, 1641
	square_note 1, 6, 8, 1674
	duty_cycle 2
	square_note 1, 7, 8, 1757
	square_note 1, 7, 8, 1758
	square_note 1, 7, 8, 1757
	square_note 1, 5, 8, 1768
	square_note 1, 5, 8, 1759
	square_note 1, 0, 8, 0
	duty_cycle 1
	square_note 1, 7, 8, 1656
	duty_cycle 0
	square_note 1, 6, 8, 1779
	square_note 1, 0, 8, 0
	square_note 1, 0, 8, 0
	duty_cycle 2
	square_note 1, 8, 8, 1848
	square_note 1, 0, 8, 0
	square_note 1, 7, 8, 1851
	square_note 1, 7, 8, 1867
	duty_cycle 3
	square_note 1, 7, 8, 1855
	duty_cycle 2
	square_note 1, 5, 8, 1882
	square_note 1, 9, 8, 1892
	square_note 1, 5, 8, 1909
	duty_cycle 3
	square_note 1, 6, 8, 1902
	duty_cycle 2
	square_note 1, 5, 8, 1922
	square_note 1, 3, 8, 1923
	square_note 1, 2, 8, 1920
	square_note 1, 2, 8, 1921
	square_note 1, 1, 8, 1566
.loop
	square_note 1, 0, 8, 0
	sound_loop 9, .loop
	square_note 0, 0, 8, 0
	sound_ret

Cry_Regieleki_Ch8:
	noise_note 1, 1, 8, 75
	noise_note 1, 1, 8, 75
	sound_call Cry_Regieleki_34
.loop
	noise_note 1, 5, 8, 75
	sound_loop 4, .loop
	noise_note 1, 3, 8, 75
	sound_call Cry_Regieleki_132
	noise_note 1, 2, 8, 75
	noise_note 1, 4, 8, 75
	noise_note 1, 2, 8, 75
	sound_call Cry_Regieleki_34
	noise_note 1, 5, 8, 75
	noise_note 1, 5, 8, 75
.loop2
	noise_note 1, 4, 8, 75
	sound_loop 3, .loop2
	noise_note 1, 3, 8, 75
	sound_call Cry_Regieleki_34
	sound_call Cry_Regieleki_132
	noise_note 1, 4, 8, 75
	noise_note 1, 5, 8, 75
	noise_note 1, 4, 8, 75
	sound_call Cry_Regieleki_132
.loop3
	noise_note 1, 1, 8, 75
	sound_loop 3, .loop3
.loop4
	noise_note 1, 0, 8, 75
	sound_loop 9, .loop4
	noise_note 0, 0, 8, 75
	sound_ret

Cry_Regieleki_34:
	noise_note 1, 3, 8, 75
	noise_note 1, 4, 8, 75
	sound_ret

Cry_Regieleki_132:
	noise_note 1, 3, 8, 75
	noise_note 1, 2, 8, 75
	sound_ret

Cry_Regidrago:
	channel_count 3
	channel 5, Cry_Regidrago_Ch5
	channel 6, Cry_Regidrago_Ch6
	channel 8, Cry_Regidrago_Ch8

Cry_Regidrago_Ch5:
	square_note 0, 0, 8, 0
	duty_cycle 2
	square_note 0, 1, 8, 410
	square_note 0, 5, 8, 410
	duty_cycle 1
	square_note 0, 10, 8, 410
	duty_cycle 2
	square_note 0, 13, 8, 410
	square_note 0, 13, 8, 410
	square_note 0, 12, 8, 410
	square_note 0, 13, 8, 1493
	duty_cycle 1
	square_note 0, 9, 8, 1436
	duty_cycle 2
	square_note 0, 12, 8, 410
	square_note 0, 13, 8, 450
	square_note 0, 9, 8, 1430
	duty_cycle 1
	square_note 0, 13, 8, 654
	duty_cycle 0
	square_note 0, 9, 8, 763
	duty_cycle 1
	square_note 0, 10, 8, 683
	duty_cycle 2
	square_note 0, 13, 8, 1386
	duty_cycle 1
	square_note 0, 12, 8, 834
	square_note 0, 12, 8, 1506
	square_note 0, 10, 8, 737
	duty_cycle 2
	square_note 0, 13, 8, 1412
	duty_cycle 1
	square_note 0, 11, 8, 763
	duty_cycle 0
	square_note 0, 9, 8, 592
	square_note 0, 8, 8, 856
	duty_cycle 3
	square_note 0, 7, 8, 811
	duty_cycle 2
	square_note 0, 7, 8, 410
	square_note 0, 6, 8, 1399
	duty_cycle 3
	square_note 0, 5, 8, 683
	duty_cycle 2
	square_note 0, 6, 8, 410
	duty_cycle 0
	square_note 0, 5, 8, 410
	duty_cycle 2
	square_note 0, 3, 8, 654
	square_note 0, 3, 8, 410
	square_note 0, 4, 8, 683
	square_note 0, 8, 8, 711
	square_note 0, 11, 8, 683
	square_note 0, 13, 8, 559
	square_note 0, 12, 8, 524
	square_note 0, 13, 8, 524
	square_note 0, 13, 8, 711
	square_note 0, 11, 8, 737
	duty_cycle 1
	square_note 0, 13, 8, 918
	square_note 0, 10, 8, 410
	duty_cycle 2
	square_note 0, 7, 8, 1098
	square_note 0, 7, 8, 1593
	duty_cycle 3
	square_note 0, 4, 8, 1605
	duty_cycle 2
	square_note 0, 5, 8, 1502
	square_note 0, 6, 8, 623
	square_note 0, 8, 8, 623
	square_note 0, 11, 8, 683
	square_note 0, 13, 8, 524
	square_note 0, 13, 8, 524
	square_note 0, 13, 8, 711
	square_note 0, 12, 8, 737
	square_note 0, 12, 8, 763
	duty_cycle 1
	square_note 0, 13, 8, 1125
	square_note 0, 8, 8, 1098
	square_note 0, 8, 8, 811
	duty_cycle 3
	square_note 0, 4, 8, 1608
	duty_cycle 1
	square_note 0, 4, 8, 1611
	duty_cycle 2
	square_note 0, 5, 8, 1098
	square_note 0, 8, 8, 1055
	duty_cycle 0
	square_note 0, 10, 8, 592
	duty_cycle 2
	square_note 0, 13, 8, 1138
	duty_cycle 3
	square_note 0, 13, 8, 918
	duty_cycle 2
	square_note 0, 13, 8, 1447
	square_note 0, 10, 8, 956
	square_note 0, 13, 8, 1055
	square_note 0, 12, 8, 1365
	square_note 0, 13, 8, 1320
	square_note 0, 13, 8, 1186
	square_note 0, 11, 8, 1379
	square_note 0, 13, 8, 1386
	square_note 0, 13, 8, 1197
	duty_cycle 1
	square_note 0, 11, 8, 991
	duty_cycle 2
	square_note 0, 13, 8, 1040
	square_note 0, 12, 8, 1186
	duty_cycle 1
	square_note 0, 9, 8, 1024
	duty_cycle 3
	square_note 0, 10, 8, 1430
	duty_cycle 1
	square_note 0, 8, 8, 918
	duty_cycle 3
	square_note 0, 9, 8, 410
	duty_cycle 1
	square_note 0, 8, 8, 811
	square_note 0, 5, 8, 811
	duty_cycle 2
	square_note 0, 4, 8, 1412
	square_note 0, 3, 8, 1386
	square_note 0, 2, 8, 1424
	duty_cycle 1
	square_note 0, 2, 8, 1424
	duty_cycle 2
	square_note 0, 1, 8, 1430
	duty_cycle 1
	square_note 0, 1, 8, 1825
.loop
	square_note 0, 0, 8, 0
	sound_loop 8, .loop
	sound_ret

Cry_Regidrago_Ch6:
	square_note 0, 0, 8, 0
	duty_cycle 3
	square_note 0, 1, 8, 1488
	duty_cycle 1
	square_note 0, 2, 8, 1424
.loop
	square_note 0, 0, 8, 0
	sound_loop 3, .loop
	duty_cycle 2
	square_note 0, 4, 8, 1536
	square_note 0, 6, 8, 1418
	square_note 0, 4, 8, 1506
	square_note 0, 0, 8, 0
	duty_cycle 0
	square_note 0, 6, 8, 1430
	duty_cycle 2
	square_note 0, 4, 8, 1506
	square_note 0, 0, 8, 0
	duty_cycle 0
	square_note 0, 4, 8, 1258
	duty_cycle 2
	square_note 0, 5, 8, 1452
	square_note 0, 0, 8, 0
	square_note 0, 5, 8, 1351
	square_note 0, 6, 8, 1430
	duty_cycle 3
	square_note 0, 6, 8, 1473
	duty_cycle 2
	square_note 0, 6, 8, 1312
	square_note 0, 0, 8, 0
	duty_cycle 3
	square_note 0, 3, 8, 1548
	duty_cycle 2
	square_note 0, 5, 8, 1524
	duty_cycle 3
	square_note 0, 3, 8, 1502
	duty_cycle 2
	square_note 0, 4, 8, 1412
	duty_cycle 0
	square_note 0, 2, 8, 974
	duty_cycle 3
	square_note 0, 2, 8, 991
	duty_cycle 1
	square_note 0, 3, 8, 834
	duty_cycle 3
	square_note 0, 2, 8, 878
	square_note 0, 1, 8, 1511
	duty_cycle 2
	square_note 0, 2, 8, 1599
	duty_cycle 3
	square_note 0, 2, 8, 1577
	duty_cycle 2
	square_note 0, 4, 8, 1008
	square_note 0, 0, 8, 0
	square_note 0, 0, 8, 0
	duty_cycle 3
	square_note 0, 6, 8, 898
	duty_cycle 1
	square_note 0, 6, 8, 898
	duty_cycle 2
	square_note 0, 6, 8, 1008
	duty_cycle 1
	square_note 0, 5, 8, 1605
	square_note 0, 0, 8, 0
	duty_cycle 3
	square_note 0, 3, 8, 1596
	duty_cycle 1
	square_note 0, 2, 8, 1617
	duty_cycle 2
	square_note 0, 4, 8, 1544
	square_note 0, 2, 8, 1555
	square_note 0, 3, 8, 1559
	square_note 0, 2, 8, 1555
	square_note 0, 3, 8, 1593
	duty_cycle 1
	square_note 0, 6, 8, 1611
	duty_cycle 2
	square_note 0, 6, 8, 898
	duty_cycle 3
	square_note 0, 7, 8, 898
	duty_cycle 2
	square_note 0, 6, 8, 1008
	duty_cycle 0
	square_note 0, 4, 8, 1150
	duty_cycle 2
	square_note 0, 6, 8, 1040
	square_note 0, 6, 8, 592
	square_note 0, 2, 8, 856
	square_note 0, 4, 8, 1070
	square_note 0, 2, 8, 1563
	square_note 0, 2, 8, 1412
	duty_cycle 3
	square_note 0, 2, 8, 856
	duty_cycle 2
	square_note 0, 5, 8, 788
	square_note 0, 6, 8, 1186
	duty_cycle 3
	square_note 0, 6, 8, 1424
	duty_cycle 2
	square_note 0, 7, 8, 1138
	duty_cycle 0
	square_note 0, 5, 8, 1150
	duty_cycle 2
	square_note 0, 6, 8, 1174
	square_note 0, 6, 8, 1229
	duty_cycle 0
	square_note 0, 5, 8, 1249
	duty_cycle 3
	square_note 0, 4, 8, 1186
	square_note 0, 6, 8, 974
	duty_cycle 0
	square_note 0, 6, 8, 991
	duty_cycle 2
	square_note 0, 6, 8, 1055
	duty_cycle 3
	square_note 0, 7, 8, 1008
	duty_cycle 2
	square_note 0, 6, 8, 1365
	duty_cycle 0
	square_note 0, 7, 8, 1372
	duty_cycle 2
	square_note 0, 6, 8, 991
	square_note 0, 5, 8, 1208
	square_note 0, 5, 8, 1502
	duty_cycle 0
	square_note 0, 3, 8, 1405
	duty_cycle 1
	square_note 0, 4, 8, 1436
	square_note 0, 0, 8, 0
	duty_cycle 3
	square_note 0, 2, 8, 1515
	duty_cycle 1
	square_note 0, 2, 8, 1488
	duty_cycle 3
	square_note 0, 2, 8, 1473
	duty_cycle 2
	square_note 0, 1, 8, 1846
	square_note 0, 1, 8, 1843
	duty_cycle 0
	square_note 0, 1, 8, 1837
	duty_cycle 3
	square_note 0, 1, 8, 1773
.loop2
	square_note 0, 0, 8, 0
	sound_loop 8, .loop2
	sound_ret

Cry_Regidrago_Ch8:
	noise_note 0, 0, 8, 75
	sound_call Cry_Regidrago_0
	noise_note 0, 2, 8, 75
.loop
	noise_note 0, 3, 8, 75
	sound_loop 4, .loop
	noise_note 0, 2, 8, 75
	noise_note 0, 2, 8, 75
	noise_note 0, 3, 8, 75
	noise_note 0, 1, 8, 75
	noise_note 0, 4, 8, 75
	sound_call Cry_Regidrago_0284
.loop3
	noise_note 0, 3, 8, 75
	sound_loop 5, .loop3
	sound_call Cry_Regidrago_0
	noise_note 0, 2, 8, 75
.loop4
	noise_note 0, 1, 8, 75
	sound_loop 8, .loop4
	sound_call Cry_Regidrago_0284
	sound_call Cry_Regidrago_0283
	noise_note 0, 3, 8, 75
	sound_call Cry_Regidrago_0283
	sound_call Cry_Regidrago_018
.loop8
	noise_note 0, 1, 8, 75
	sound_loop 3, .loop8
.loop9
	noise_note 0, 2, 8, 75
	sound_loop 6, .loop9
.loop10
	sound_call Cry_Regidrago_018
	sound_loop 2, .loop10
.loop11
	noise_note 0, 1, 8, 75
	sound_loop 4, .loop11
	sound_call Cry_Regidrago_0283
	noise_note 0, 3, 8, 75
	noise_note 0, 1, 8, 75
	sound_call Cry_Regidrago_0284
	sound_call Cry_Regidrago_018
	noise_note 0, 2, 8, 75
.loop14
	noise_note 0, 1, 8, 75
	sound_loop 5, .loop14
	noise_note 0, 0, 8, 75
	sound_call Cry_Regidrago_0
.loop15
	noise_note 0, 0, 8, 75
	sound_loop 15, .loop15
	sound_ret

Cry_Regidrago_0:
	noise_note 0, 1, 8, 75
	noise_note 0, 1, 8, 75
	sound_ret

Cry_Regidrago_0284:
.loop
	noise_note 0, 2, 8, 75
	sound_loop 4, .loop
	sound_ret

Cry_Regidrago_0283:
.loop
	noise_note 0, 2, 8, 75
	sound_loop 3, .loop
	sound_ret

Cry_Regidrago_018:
	noise_note 0, 1, 8, 75
	noise_note 0, 2, 8, 75
	sound_ret

Cry_Regigigas:
	channel_count 4
	channel 5, Cry_Regigigas_Ch5
	channel 6, Cry_Regigigas_Ch6
	channel 7, Cry_Regigigas_Ch7
	channel 8, Cry_Regigigas_Ch8

Cry_Regigigas_Ch5:
	duty_cycle_pattern 2, 2, 1, 1
	square_note 2, 11, 8, 228
	square_note 2, 12, 8, 176
	square_note 2, 12, 8, 176
	square_note 2, 13, 8, 763
	square_note 2, 12, 8, 559
	square_note 2, 12, 8, 488
	square_note 2, 14, 8, 1441
	square_note 2, 12, 8, 1755
	square_note 2, 12, 8, 1800
	square_note 2, 12, 8, 1823
	square_note 2, 13, 8, 120
	square_note 2, 13, 8, 1758
	square_note 2, 13, 8, 410
	square_note 2, 13, 8, 1796
	square_note 2, 12, 8, 1758
	square_note 2, 13, 8, 1806
	square_note 2, 12, 8, 1447
	square_note 2, 12, 8, 1751
	square_note 2, 12, 8, 1915
	square_note 2, 12, 8, 1743
	square_note 2, 12, 8, 1915
	square_note 2, 12, 8, 1430
	square_note 2, 12, 8, 1463
	square_note 2, 12, 8, 1524
	square_note 2, 12, 8, 1418
	square_note 2, 11, 8, 1916
	square_note 2, 13, 8, 1797
	square_note 2, 12, 8, 1515
	square_note 2, 11, 8, 1524
	square_note 2, 10, 8, 1430
	square_note 2, 9, 8, 1430
	square_note 2, 9, 8, 1782
	square_note 2, 9, 8, 1788
	square_note 2, 7, 8, 1792
	square_note 1, 4, 8, 1779
	sound_ret

Cry_Regigigas_Ch6:
	duty_cycle_pattern 0, 3, 0, 3
	square_note 2, 9, 8, 1857
	square_note 2, 9, 8, 1866
	square_note 2, 10, 8, 1972
	square_note 2, 11, 8, 1925
	square_note 2, 10, 8, 1928
	square_note 2, 10, 8, 1775
	square_note 2, 11, 8, 1745
	square_note 2, 10, 8, 1807
	square_note 2, 9, 8, 1835
	square_note 2, 10, 8, 1848
	square_note 2, 11, 8, 1916
	square_note 2, 10, 8, 1944
	square_note 2, 10, 8, 1917
	square_note 2, 10, 8, 1944
	square_note 2, 10, 8, 1812
	square_note 2, 11, 8, 1762
	square_note 2, 9, 8, 1916
	square_note 2, 10, 8, 1915
	square_note 2, 9, 8, 1943
	square_note 2, 10, 8, 1943
	square_note 2, 9, 8, 1918
	square_note 2, 9, 8, 1888
	square_note 2, 10, 8, 1786
	square_note 2, 9, 8, 1837
	square_note 2, 10, 8, 1753
	square_note 2, 9, 8, 1834
	square_note 2, 10, 8, 1849
	square_note 2, 10, 8, 1803
	square_note 2, 9, 8, 1763
	square_note 2, 8, 8, 1502
	square_note 2, 7, 8, 1515
	square_note 2, 7, 8, 1789
	square_note 2, 7, 8, 1856
	square_note 2, 5, 8, 1841
	square_note 1, 3, 8, 1908
	sound_ret

Cry_Regigigas_Ch7:
	square_note 2, 2, 8, 1138
	square_note 2, 2, 8, 1112
	square_note 2, 2, 8, 1112
	square_note 2, 2, 7, 1406
	square_note 2, 2, 9, 1304
	square_note 2, 2, 7, 1268
	square_note 2, 2, 6, 1745
	square_note 2, 2, 4, 1902
	square_note 2, 2, 7, 1924
	square_note 2, 2, 4, 1936
	square_note 2, 2, 7, 1084
	square_note 2, 2, 1, 1903
	square_note 2, 2, 7, 1229
	square_note 2, 2, 0, 1922
	square_note 2, 2, 1, 1903
	square_note 2, 2, 3, 1927
	square_note 2, 2, 6, 1748
	square_note 2, 2, 3, 1900
	square_note 2, 2, 1, 1982
	square_note 2, 2, 5, 1896
	square_note 2, 2, 4, 1982
	square_note 2, 2, 7, 1739
	square_note 2, 2, 4, 1756
	square_note 2, 2, 7, 1786
	square_note 2, 2, 7, 1733
	square_note 2, 2, 1, 1982
	square_note 2, 2, 1, 1923
	square_note 2, 2, 2, 1782
	square_note 2, 2, 6, 1786
	square_note 2, 2, 5, 1739
	square_note 2, 2, 4, 1739
	square_note 2, 2, 4, 1915
	square_note 2, 2, 9, 1918
	square_note 2, 3, 9, 1920
	square_note 1, 3, 2, 1914
	sound_ret

Cry_Regigigas_Ch8:
	noise_note 5, 12, 8, 36
	noise_note 5, 13, 2, 36
	noise_note 5, 13, 2, 52
	noise_note 5, 13, 2, 68
	noise_note 5, 13, 5, 92
	noise_note 5, 13, 8, 76
	noise_note 5, 12, 3, 76
	noise_note 5, 11, 8, 76
	noise_note 5, 11, 4, 76
	noise_note 5, 11, 4, 76
	noise_note 5, 11, 3, 76
	noise_note 5, 11, 3, 76
	noise_note 5, 11, 8, 76
	noise_note 5, 11, 2, 76
	noise_note 5, 10, 3, 92
	noise_note 5, 8, 8, 76
	noise_note 5, 7, 2, 76
	noise_note 1, 4, 1, 76
	sound_ret

Cry_Kangaskhan:
	channel_count 3
	channel 5, Cry_Kangaskhan_Ch5
	channel 6, Cry_Kangaskhan_Ch6
	channel 8, Cry_Kangaskhan_Ch8

Cry_Kangaskhan_Ch5:
	duty_cycle_pattern 3, 3, 0, 0
	square_note 4, 15, 7, 1544
	square_note 6, 14, 6, 1536
	square_note 6, 13, 7, 1520
	square_note 6, 12, 4, 1504
	square_note 5, 13, 3, 1472
	square_note 4, 13, 3, 1440
	square_note 8, 14, 1, 1408
	sound_ret

Cry_Kangaskhan_Ch6:
	duty_cycle_pattern 0, 0, 2, 2
	square_note 4, 12, 7, 1284
	square_note 6, 10, 6, 1282
	square_note 6, 9, 7, 1265
	square_note 4, 11, 4, 1249
	square_note 5, 10, 3, 1218
	square_note 4, 11, 3, 1187
	square_note 8, 12, 1, 1154
	sound_ret

Cry_Kangaskhan_Ch8:
	noise_note 12, 14, 4, 76
	noise_note 10, 12, 7, 92
	noise_note 12, 11, 6, 76
	noise_note 15, 10, 2, 92
	sound_ret

Cry_Cubchoo:
	channel_count 2
	channel 5, Cry_Cubchoo_Ch5
	channel 6, Cry_Cubchoo_Ch6

Cry_Cubchoo_Ch5:
	duty_cycle_pattern 3, 2, 1, 0
	sound_jump Cry_Cubchoo_Growlithe_Body_1

Cry_Cubchoo_Ch6:
	duty_cycle $0
	sound_jump Cry_Cubchoo_Growlithe_Body_2

Cry_Cubchoo_Growlithe_Body_1:
	square_note 3, 15, 4, 1601
	square_note 13, 13, 6, 1825
	square_note 8, 15, 4, 1817
	square_note 8, 12, 1, 1818
	sound_ret

Cry_Cubchoo_Growlithe_Body_2:
	square_note 4, 15, 4, 1408
	square_note 14, 14, 6, 1760
	square_note 8, 13, 5, 1752
	square_note 8, 13, 1, 1756
	sound_ret

Cry_Karrablast:
	channel_count 2
	channel 5, Cry_Karrablast_Ch5
	channel 6, Cry_Karrablast_Ch6

Cry_Karrablast_Ch5:
	duty_cycle_pattern 1, 0, 3, 0
	square_note 12, 15, 2, 1858
	square_note 4, 15, 8, 1868
	square_note 4, 14, 8, 1744
	square_note 8, 14, 2, 1756
	sound_ret

Cry_Karrablast_Ch6:
	duty_cycle_pattern 3, 0, 1, 0
	square_note 12, 0, 2, 0
	square_note 4, 0, 8, 0
	square_note 4, 14, 8, 1814
	square_note 8, 14, 4, 1826
	sound_ret

Cry_Shelmet:
	channel_count 2
	channel 5, Cry_Shelmet_Ch5
	channel 6, Cry_Shelmet_Ch6

Cry_Shelmet_Ch5:
	duty_cycle_pattern 3, 0, 0, 3
	square_note 9, 15, 8, 1858
	square_note 7, 15, 8, 1868
	square_note 9, 10, 8, 1848
	square_note 12, 15, 1, 1868
	sound_ret

Cry_Shelmet_Ch6:
	duty_cycle_pattern 2, 0, 2, 3
	square_note 9, 8, -7, 1848
	square_note 8, 8, -7, 1858
	square_note 8, 4, -7, 1838
	square_note 12, 8, 1, 1858
	sound_ret

Cry_Azurill:
	channel_count 3
	channel 5, Cry_Azurill_Ch5
	channel 7, Cry_Azurill_Ch7
	channel 8, Cry_Azurill_Ch8

Cry_Azurill_Ch5:
	duty_cycle 2
	square_note 0, 9, 8, 1987
	square_note 1, 12, 8, 1987
	square_note 0, 15, 8, 1986
	square_note 1, 15, 8, 1985
	square_note 1, 15, 8, 1984
	square_note 0, 12, 8, 1983
	square_note 0, 15, 8, 1982
	square_note 0, 6, 8, 1982
	square_note 0, 3, 8, 1980
	square_note 0, 3, 8, 1979
	square_note 0, 6, 8, 1980
	square_note 0, 9, 8, 1978
	square_note 0, 12, 8, 1995
	square_note 0, 9, 8, 1996
	square_note 0, 6, 8, 1996
	square_note 0, 9, 8, 1996
	square_note 0, 12, 8, 1995
	square_note 0, 12, 8, 1994
	square_note 0, 15, 8, 1993
	square_note 0, 9, 8, 1993
	square_note 0, 12, 8, 1991
	square_note 0, 6, 8, 1990
	square_note 0, 3, 8, 1990
	square_note 1, 6, 8, 1989
	square_note 0, 3, 8, 1988
	sound_ret

Cry_Azurill_Ch7:
	square_note 5, 1, 1, 2017
	square_note 1, 1, 1, 2016
	square_note 1, 1, 1, 2015
	square_note 0, 2, 1, 2015
	square_note 0, 3, 1, 2014
	square_note 1, 2, 1, 2014
	square_note 0, 1, 1, 2013
	square_note 0, 1, 1, 2021
	square_note 3, 1, 1, 2022
	square_note 1, 1, 1, 2021
	square_note 1, 1, 1, 2020
	square_note 2, 2, 1, 2019
	square_note 0, 2, 1, 2018
	square_note 0, 3, 1, 2018
	sound_ret

Cry_Azurill_Ch8:
	noise_note 8, 8, 8, 92
	sound_call Cry_Azurill_1f888
	noise_note 1, 0, 8, 0
	noise_note 11, 8, 8, 92
	noise_note 0, 0, 8, 0
	noise_note 1, 8, 8, 92
	noise_note 0, 0, 8, 0
	sound_ret

Cry_Azurill_1f888:
	noise_note 0, 15, 8, 92
	noise_note 0, 8, 8, 92
	sound_ret

Cry_Heliolisk:
	channel_count 3
	channel 5, Cry_Heliolisk_Ch5
	channel 6, Cry_Heliolisk_Ch6
	channel 8, Cry_Heliolisk_Ch8

Cry_Heliolisk_Ch5:
	duty_cycle 0
	square_note 7, 12, 6, $0720
	square_note 2, 0, 0, $0000
	square_note 7, 12, 6, $0700
	square_note 2, 0, 0, $0000
	square_note 3, 12, 7, $0740
	square_note 1, 0, 0, $0000
	square_note 7, 12, 6, $0720
	square_note 3, 0, 0, $0000
	square_note 15, 12, 4, $0700
	square_note 15, 12, 4, $0760
	square_note 3, 12, 6, $0750
	sound_ret

Cry_Heliolisk_Ch6:
	duty_cycle 1
	square_note 7, 11, 6, $071a
	square_note 2, 0, 0, $0000
	square_note 7, 11, 6, $06fa
	square_note 2, 0, 0, $0000
	square_note 3, 11, 7, $073c
	square_note 1, 0, 0, $0000
	square_note 7, 12, 6, $071c
	square_note 3, 0, 0, $0000
	square_note 15, 11, 4, $0700
	square_note 15, 11, 4, $0760
	square_note 3, 12, 6, $0750
	sound_ret

Cry_Heliolisk_Ch8:
	noise_note 7, 0, 0, $00
	sound_loop 5, Cry_Heliolisk_Ch8
	noise_note 15, 9, 4, $60
	noise_note 15, 9, 4, $68
	noise_note 3, 9, 6, $64
	sound_ret

Cry_Manectric:
	channel_count 3
	channel 5, Cry_Manectric_Ch5
	channel 6, Cry_Manectric_Ch6
	channel 8, Cry_Manectric_Ch8

Cry_Manectric_Ch5:
	duty_cycle_pattern 3, 3, 0, 0
	square_note 15, 14, 0, $0780
	square_note 15, 15, 0, $0784
	square_note 15, 12, 3, $05e0
	square_note 15, 12, 4, $0600
	square_note 10, 6, 12, $0780
	square_note 8, 7, 1, $0784
	sound_ret

Cry_Manectric_Ch6:
	duty_cycle_pattern 0, 0, 1, 1
	square_note 15, 10, 0, $0741
	square_note 15, 11, 0, $0743
	square_note 15, 9, 3, $05b1
	square_note 15, 9, 4, $05c1
	square_note 10, 4, 12, $0741
	square_note 8, 3, 1, $0746
	sound_ret

Cry_Manectric_Ch8:
	noise_note 2, 15, 2, $4c
	noise_note 6, 14, 0, $3a
	noise_note 15, 13, 0, $3a
	noise_note 8, 13, 0, $2c
	noise_note 6, 14, 6, $4c
	noise_note 12, 7, 13, $4c
	noise_note 15, 13, 3, $4c
	sound_ret

Cry_Crabrawler:
	channel_count 2
	channel 5, Cry_Crabrawler_Ch5
	channel 6, Cry_Crabrawler_Ch6

Cry_Crabrawler_Ch5:
	duty_cycle_pattern 0, 0, 0, 0
	square_note 1, 15, 1, $0798
	square_note 7, 15, 4, $072f
	square_note 7, 0, 0, $0000
	square_note 16, 15, 4, $07a9
	sound_ret

Cry_Crabrawler_Ch6:
	duty_cycle_pattern 0, 0, 0, 0
	square_note 1, 15, 1, $0796
	square_note 7, 15, 4, $072d
	square_note 7, 0, 0, $0000
	square_note 16, 15, 4, $07a7
	sound_ret

Cry_Chatot:
	channel_count 3
	channel 5, Cry_Chatot_Ch5
	channel 6, Cry_Chatot_Ch6
	channel 8, Cry_Chatot_Ch8

Cry_Chatot_Ch5:
	duty_cycle_pattern 0, 1, 2, 3
	square_note 4, 13, 3, $0740
	square_note 9, 12, 6, $0720
	square_note 0, 0, 0, $0000
	square_note 15, 14, 5, $0760
	sound_ret

Cry_Chatot_Ch6:
	duty_cycle_pattern 2, 0, 0, 1
	square_note 1, 12, 3, $0701
	square_note 2, 12, 3, $0708
	square_note 9, 10, 6, $06f1
	square_note 0, 0, 0, $0000
	square_note 15, 13, 7, $0741

Cry_Chatot_Ch8:
	sound_ret

Cry_Goomy:
	channel_count 3
	channel 5, Cry_Goomy_Ch5
	channel 6, Cry_Goomy_Ch6
	channel 8, Cry_Goomy_Ch8

Cry_Goomy_Ch5:
	duty_cycle_pattern 0, 0, 3, 3
	square_note 8, 15, 2, $047e
	square_note 0, 0, 0, $0000
	square_note 8, 15, 2, $0514
	square_note 0, 0, 0, $0000
	square_note 8, 15, 2, $0546
	square_note 0, 0, 0, $0000
	duty_cycle_pattern 0, 3, 0, 3
	square_note 5, 8, 3, $0622
	sound_ret

Cry_Goomy_Ch6:
	duty_cycle_pattern 2, 0, 3, 1
	square_note 9, 5, 7, $0514
	square_note 0, 0, 7, $012c
	square_note 9, 5, 7, $05dc
	square_note 0, 0, 7, $012c
	square_note 9, 5, 7, $0640
	square_note 0, 0, 7, $012c
	square_note 15, 13, 5, $066e
	square_note 0, 13, 5, $066e
	duty_cycle_pattern 0, 0, 2, 3
	square_note 2, 7, 6, $05dc
	square_note 0, 0, 0, $0000
	square_note 2, 7, 6, $0578
	square_note 0, 0, 0, $0000
	square_note 2, 7, 4, $0514
	sound_ret

Cry_Goomy_Ch8:
	noise_note 1, 0, 1, $00

Cry_Amaura:
	channel_count 2
	channel 5, Cry_Amaura_Ch5
	channel 6, Cry_Amaura_Ch6

Cry_Amaura_Ch5:
	duty_cycle 1
	square_note 4, 6, 8, $075c
	square_note 2, 14, 8, $0764
	square_note 2, 14, 8, $076b
	square_note 2, 14, 8, $0770
	square_note 3, 15, 4, $076b
	square_note 4, 7, 9, $075d
	square_note 6, 14, 8, $0782
	square_note 6, 14, 8, $0780
	square_note 6, 15, 1, $077e
	sound_ret

Cry_Amaura_Ch6:
	duty_cycle_pattern 1, 0, 0, 1
	square_note 4, 6, 8, $0758
	square_note 2, 14, 8, $0760
	square_note 2, 14, 8, $0767
	square_note 2, 14, 8, $076c
	square_note 3, 15, 4, $0767
	square_note 4, 7, 9, $0759
	square_note 6, 14, 8, $077e
	square_note 6, 14, 8, $077c
	square_note 6, 15, 1, $077a
	sound_ret
