import 'package:mohan/utils/attraction_model.dart';

final List<Attraction> allAttractions = [
  Attraction(
    id: '1',
    name: 'Taj Mahal',
    description:
        'An ivory-white marble mausoleum on the Yamuna river, a UNESCO World Heritage Site.',
    imageUrl:
        'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1d/Taj_Mahal_%28Edited%29.jpeg/800px-Taj_Mahal_%28Edited%29.jpeg',
    latitude: 27.1751, // Agra
    longitude: 78.0421,
  ),
  Attraction(
    id: '2',
    name: 'Gateway of India',
    description:
        'An iconic arch-monument in Mumbai, built to commemorate the landing of King George V and Queen Mary.',
    imageUrl:
        'https://imgs.search.brave.com/N6robLCnrWUFZGxLr6LuRZfg3J_62t0CetUpQOaxqzs/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9zN2Fw/MS5zY2VuZTcuY29t/L2lzL2ltYWdlL2lu/Y3JlZGlibGVpbmRp/YS9nYXRld2F5LW9m/LWluZGlhLW11bWJh/aS1tYWhhcmFzaHRy/YS1hdHRyLWFib3V0/P3FsdD04MiZ0cz0x/NzQyMTY0OTMzNjk0',
    latitude: 18.9220, // Mumbai
    longitude: 72.8347,
  ),
  Attraction(
    id: '3',
    name: 'Hawa Mahal',
    description:
        'The "Palace of Winds" in Jaipur, famous for its intricate facade with 953 small windows.',
    imageUrl:
        'https://imgs.search.brave.com/yUiQpCqaHq3QAATz55uuPVqHsWJdgGY2yoFFLt04u5Y/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9pbWcu/ZnJlZXBpay5jb20v/cHJlbWl1bS1waG90/by9zcGVjdGFjdWxh/ci1zaG90LWhhd2Et/bWFoYWwtamFpcHVy/LXBhbGFjZS13aW5k/LWluZGlhXzY2NTM0/Ni04Njk3Ni5qcGc_/c2VtdD1haXNfaHli/cmlkJnc9NzQwJnE9/ODA',
    latitude: 26.9239, // Jaipur
    longitude: 75.8267,
  ),
  Attraction(
    id: '4',
    name: 'Victoria Memorial',
    description:
        'A large marble building in Kolkata, dedicated to the memory of Queen Victoria.',
    imageUrl:
        'https://imgs.search.brave.com/tesT1R-iMYPhpoOfn7wEHvWzzOOzOpN0t_GtSZorkIA/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9zN2Fw/MS5zY2VuZTcuY29t/L2lzL2ltYWdlL2lu/Y3JlZGlibGVpbmRp/YS92aWN0b3JpYS1t/ZW1vcmlhbC1rb2xr/YXRhLXdiLTEtYXR0/ci1oZXJvP3FsdD04/MiZ0cz0xNzQyOTgw/OTY0NTM0',
    latitude: 22.5448, // Kolkata
    longitude: 88.3426,
  ),
  Attraction(
    id: '5',
    name: 'Marina Beach',
    description:
        'The second-longest urban beach in the world, located in Chennai.',
    imageUrl:
        'https://imgs.search.brave.com/ZS_ODFFsNqYVI8hcEPeRYJykzkMpsqlJ4NbWTxz5PLk/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9zN2Fw/MS5zY2VuZTcuY29t/L2lzL2ltYWdlL2lu/Y3JlZGlibGVpbmRp/YS9tYXJpbmEtYmVh/Y2gtY2hlbm5haS10/YW1pbC1uYWR1LTEt/YXR0ci1oZXJvP3Fs/dD04MiZ0cz0xNzI2/NjU1MDgxNjg5',
    latitude: 13.0478, // Chennai
    longitude: 80.2828,
  ),
  Attraction(
    id: '6',
    name: 'Kapaleeshwarar Temple',
    description:
        'An ancient Hindu temple dedicated to Lord Shiva, exemplifying Dravidian architecture in Chennai.',
    imageUrl:
        'https://imgs.search.brave.com/t4tWS0zI6sVw520OaU4jJeLTVkKXgpq6eqzyQPl3XA0/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9tZWRp/YS5nZXR0eWltYWdl/cy5jb20vaWQvMTE3/MTg3OTY0MC9waG90/by9rYXBhbGVlc2h3/YXJhci10ZW1wbGUt/bXlsYXBvcmUtY2hl/bm5haS10YW1pbC1u/YWR1LWluZGlhLmpw/Zz9zPTYxMng2MTIm/dz0wJms9MjAmYz1L/UUt6VDk1a2NKRDFS/RW82NDBqcUhYX2o4/Qm1hSWFzcy1TYlBJ/dUVmMzFrPQ',
    latitude: 13.0339, // Chennai
    longitude: 80.2705,
  ),
  Attraction(
    id: '7',
    name: 'Mysore Palace',
    description:
        'A historical palace and a royal residence at Mysore in the Indian State of Karnataka.',
    imageUrl:
        'https://imgs.search.brave.com/hZRdAxH1GBfindk5nTDq4-LWaW-TEqbjpVBatST4Y-M/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly93d3cu/Y3VsdHVyYWxpbmRp/YS5uZXQvaWxpaW1h/Z2VzL015c29yZS1Q/YWxhY2UtaWxpLTQx/LWltZy0zLmpwZw',
    latitude: 12.3052, // Mysore
    longitude: 76.6547,
  ),
  Attraction(
    id: '8',
    name: 'Red Fort',
    description:
        'A historic fort in the city of Delhi, serving as the main residence of the Mughal emperors.',
    imageUrl:
        'https://imgs.search.brave.com/J1Nro4_b8VwsW9CbIq0X2Ah9tal8iSJVHUm4SCUWSN0/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9tZWRp/YS5pc3RvY2twaG90/by5jb20vaWQvMTIy/MjE2NjI2Mi9waG90/by90aGUtcmVkLWZv/cnQtaXMtYS1oaXN0/b3JpY2FsLWZvcnQt/aW4tdGhlLWNpdHkt/b2YtZGVsaGktaW4t/aW5kaWEuanBnP3M9/NjEyeDYxMiZ3PTAm/az0yMCZjPUxCejls/bnR0N3dEXzJnSl9n/QllqQ2hEbEJ6c25v/TGR1U3N0cU1SemRF/cEE9',
    latitude: 28.6562, // Delhi
    longitude: 77.2410,
  ),
];
