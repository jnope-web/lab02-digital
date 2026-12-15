# Laboratorio 2: Sumadores y sumador/restador de 4 bits

**Integrantes:**

- Julián Ricardo Pinzón Rodríguez
- Carlos David Camacho Urrea
- John Harold Nope Aguilar

## Contenido

1. [Herramientas y estructura del proyecto](#1-herramientas-y-estructura-del-proyecto)
2. [Parte 1: Sumador de 1 bit](#2-parte-1-sumador-de-1-bit)
3. [Parte 1: Sumador de 4 bits](#3-parte-1-sumador-de-4-bits)
4. [Parte 2: Sumador/restador de 4 bits](#4-parte-2-sumadorrestador-de-4-bits)
5. [Reto: control térmico de la caldera](#5-reto-control-térmico-de-la-caldera)
6. [Simulación](#6-simulación)
7. [Implementación en la FPGA](#7-implementación-en-la-fpga)
8. [Conclusiones](#8-conclusiones)

---

## 1. Herramientas y estructura del proyecto

Para este laboratorio trabajamos con:

- Ubuntu 26.04.1 LTS en una máquina virtual de Oracle VirtualBox. Al USB Blaster lo pasamos a la máquina virtual con un filtro USB.
- Quartus Prime 25.1std.0 Build 1129 Lite Edition, para la síntesis y la implementación.
- Icarus Verilog (`iverilog`, `vvp`) y GTKWave, para la simulación.
- La tarjeta CoreEP4CE6 de Waveshare, con la FPGA Cyclone IV **EP4CE6E22C8**, montada sobre la base DVK601 y programada con el USB Blaster.

Organizamos los archivos así:

```
lab02/
├── README.md
├── parte1/
│   ├── sumador1bit.v          # sumador de 1 bit con operadores
│   ├── sumador1bit_prim.v     # sumador de 1 bit con primitivas
│   ├── sumador4bit.v          # sumador de 4 bits (4 instancias)
│   ├── top_sumador1bit.v      # top para la tarjeta (1 bit)
│   ├── top_sumador4bit.v      # top para la tarjeta (4 bits)
│   ├── sumador1bit_tb.v       # testbench
│   └── sumador4bit_tb.v       # testbench
├── parte2/
│   ├── sumador1bit.v          # copia del de la parte 1
│   ├── sumador4bit.v          # copia del de la parte 1
│   ├── sumador_restador.v     # sumador/restador de 4 bits
│   ├── caldera.v              # reto de la caldera
│   ├── top_sumador_restador.v # top para la tarjeta (sumador/restador)
│   ├── top_caldera.v          # top para la tarjeta (caldera)
│   ├── sumador_restador_tb.v  # testbench
│   └── caldera_tb.v           # testbench
└── figs/                      # foto del montaje y capturas de GTKWave
```

En `parte2` dejamos una copia de `sumador1bit.v` y `sumador4bit.v` para que el proyecto de Quartus de esa parte tuviera todos sus archivos en la misma carpeta.

---

## 2. Parte 1: Sumador de 1 bit

El sumador completo de 1 bit suma dos bits `A` y `B` y un acarreo de entrada `Ci`. Entrega el bit de suma `So` y el acarreo de salida `Co`.

### 2.1 Tabla de verdad

| A | B | Ci | Co | So |
|:-:|:-:|:--:|:--:|:--:|
| 0 | 0 | 0  | 0  | 0  |
| 0 | 0 | 1  | 0  | 1  |
| 0 | 1 | 0  | 0  | 1  |
| 0 | 1 | 1  | 1  | 0  |
| 1 | 0 | 0  | 0  | 1  |
| 1 | 0 | 1  | 1  | 0  |
| 1 | 1 | 0  | 1  | 0  |
| 1 | 1 | 1  | 1  | 1  |

### 2.2 Ecuaciones

Con los mapas de Karnaugh obtuvimos:

$$S_o = A \oplus B \oplus C_i$$

$$C_o = AB + AC_i + BC_i$$

`So` vale 1 cuando hay una cantidad impar de unos en las entradas, y `Co` vale 1 cuando al menos dos entradas valen 1.

Mapa de Karnaugh de `So` (los unos no se pueden agrupar, por eso queda una XOR):

| A \\ B Ci | 00 | 01 | 11 | 10 |
|:---:|:---:|:---:|:---:|:---:|
| **0** | 0 | 1 | 0 | 1 |
| **1** | 1 | 0 | 1 | 0 |

Mapa de Karnaugh de `Co` (tres grupos de dos unos: `AB`, `ACi` y `BCi`):

| A \\ B Ci | 00 | 01 | 11 | 10 |
|:---:|:---:|:---:|:---:|:---:|
| **0** | 0 | 0 | 1 | 0 |
| **1** | 0 | 1 | 1 | 1 |

Nos dimos cuenta de que el acarreo también se puede escribir como:

$$C_o = AB + C_i(A \oplus B)$$

Comprobamos que las dos formas son equivalentes expandiendo la XOR:

$$AB + C_i(A\bar{B} + \bar{A}B) = AB + A\bar{B}C_i + \bar{A}BC_i$$

y como $AB + A\bar{B}C_i = A(B + C_i)$ y $AB + \bar{A}BC_i = B(A + C_i)$, llegamos a $AB + AC_i + BC_i$. En la versión con operadores usamos la segunda forma, porque aprovecha la XOR que ya teníamos para la suma, y en la versión con primitivas usamos la forma del mapa de Karnaugh.

### 2.3 Descripción con operadores lógicos (`parte1/sumador1bit.v`)

```verilog
module sumador1bit(
    input  A,     // primer bit que sumamos
    input  B,     // segundo bit que sumamos
    input  Ci,    // acarreo de entrada (viene del bit anterior)
    output So,    // bit de suma
    output Co     // acarreo de salida (va al siguiente bit)
);

    // La suma vale 1 cuando hay un numero impar de unos en la
    // entrada, por eso usamos XOR entre las tres entradas.
    assign So = A ^ B ^ Ci;

    // Para el acarreo usamos la forma AB + Ci(A xor B).
    // Es igual a la del mapa de Karnaugh (AB + ACi + BCi), pero asi
    // reutilizamos la XOR de A y B que ya teniamos para la suma.
    assign Co = (A & B) | (Ci & (A ^ B));

endmodule
```

- El módulo tiene las tres entradas y las dos salidas del bloque funcional de la guía.
- Usamos `assign` porque hace una asignación continua: las salidas cambian en cuanto cambia una entrada, como en un circuito combinacional.
- Usamos los operadores `^` (XOR), `&` (AND) y `|` (OR). Quartus decide cómo implementarlos dentro de la FPGA.

Diagrama de compuertas de esta versión:

```mermaid
flowchart LR
    A([A]) --> X1["XOR"]
    B([B]) --> X1
    X1 --> X2["XOR"]
    Ci([Ci]) --> X2
    X2 --> So([So])
    A --> G1["AND"]
    B --> G1
    X1 --> G2["AND"]
    Ci --> G2
    G1 --> O1["OR"]
    G2 --> O1
    O1 --> Co([Co])
```

### 2.4 Descripción con primitivas (`parte1/sumador1bit_prim.v`)

```verilog
module sumador1bit_prim(
    input  A,
    input  B,
    input  Ci,
    output So,
    output Co
);

    // Cables internos para unir unas compuertas con otras
    wire x1;            // aqui guardamos A xor B
    wire ab, aci, bci;  // los tres productos del acarreo

    // Suma: primero hacemos A xor B y despues le sumamos Ci
    xor g1 (x1, A, B);
    xor g2 (So, x1, Ci);

    // Acarreo: usamos directamente lo que nos dio el mapa de
    // Karnaugh, Co = AB + ACi + BCi (tres AND y una OR)
    and g3 (ab, A, B);
    and g4 (aci, A, Ci);
    and g5 (bci, B, Ci);
    or  g6 (Co, ab, aci, bci);

endmodule
```

- Cada línea es una compuerta del circuito. En las primitivas de Verilog el primer argumento es la salida y los demás son las entradas: `and g3 (ab, A, B)` significa `ab = A·B`.
- Los `wire` son los cables que unen unas compuertas con otras.
- Para la suma pusimos dos XOR en cascada. Para el acarreo pusimos tres AND y una OR de tres entradas, tal como salió del mapa de Karnaugh.

Diagrama de compuertas de esta versión:

```mermaid
flowchart LR
    A([A]) --> g1["g1: XOR"]
    B([B]) --> g1
    g1 -- x1 --> g2["g2: XOR"]
    Ci([Ci]) --> g2
    g2 --> So([So])
    A --> g3["g3: AND"]
    B --> g3
    A --> g4["g4: AND"]
    Ci --> g4
    B --> g5["g5: AND"]
    Ci --> g5
    g3 -- ab --> g6["g6: OR"]
    g4 -- aci --> g6
    g5 -- bci --> g6
    g6 --> Co([Co])
```

La descripción con operadores nos quedó más corta. La de primitivas se parece más al esquemático, porque la describimos compuerta por compuerta. Las dos tienen los mismos puertos, así que cualquiera de las dos sirve dentro del sumador de 4 bits.

---

## 3. Parte 1: Sumador de 4 bits

Armamos el sumador de 4 bits con cuatro sumadores de 1 bit conectados en cascada: el acarreo de salida de cada uno entra como acarreo de entrada del siguiente.

Diagrama de bloques:

```mermaid
flowchart LR
    Ci([Ci]) --> fa0["fa0"]
    fa0 -- c1 --> fa1["fa1"]
    fa1 -- c2 --> fa2["fa2"]
    fa2 -- c3 --> fa3["fa3"]
    fa3 --> Co([Co])
    I0(["A0, B0"]) --> fa0
    I1(["A1, B1"]) --> fa1
    I2(["A2, B2"]) --> fa2
    I3(["A3, B3"]) --> fa3
    fa0 --> S0([So0])
    fa1 --> S1([So1])
    fa2 --> S2([So2])
    fa3 --> S3([So3])
```

### 3.1 Descripción (`parte1/sumador4bit.v`)

```verilog
module sumador4bit(
    input  [3:0] A,    // primer numero (A[0] es el bit menos significativo)
    input  [3:0] B,    // segundo numero
    input        Ci,   // acarreo de entrada del primer bit
    output [3:0] So,   // resultado de 4 bits
    output       Co    // acarreo final (se prende si la suma pasa de 15)
);

    // Cables que llevan el acarreo de una etapa a la otra
    wire c1, c2, c3;

    // Conectamos por nombre: .puerto_del_sumador1bit(senal_de_aqui)
    // Asi no importa el orden de los puertos y es mas facil revisar.
    sumador1bit fa0 (.A(A[0]), .B(B[0]), .Ci(Ci), .So(So[0]), .Co(c1));
    sumador1bit fa1 (.A(A[1]), .B(B[1]), .Ci(c1), .So(So[1]), .Co(c2));
    sumador1bit fa2 (.A(A[2]), .B(B[2]), .Ci(c2), .So(So[2]), .Co(c3));
    sumador1bit fa3 (.A(A[3]), .B(B[3]), .Ci(c3), .So(So[3]), .Co(Co));

endmodule
```

- `A`, `B` y `So` son vectores de 4 bits. `A[0]` es el bit menos significativo.
- Cada línea `sumador1bit faN (...)` es una **instancia** del sumador de 1 bit. Usamos la sintaxis de la guía `module_name instance_name(.port(signal))`: a la izquierda va el puerto del sumador de 1 bit y entre paréntesis la señal del sumador de 4 bits.
- `c1`, `c2` y `c3` llevan el acarreo de una etapa a la siguiente. La primera etapa recibe `Ci` y la última entrega `Co`.
- El resultado completo es `{Co, So}`, que va de 0 a 31.

El peor caso es cuando el acarreo recorre las cuatro etapas, por ejemplo $15 + 1$: cada etapa tiene que esperar el acarreo de la anterior.

---

## 4. Parte 2: Sumador/restador de 4 bits

### 4.1 Funcionamiento

Con complemento a 2 la resta se convierte en una suma:

$$A - B = A + (\sim B + 1)$$

Para no hacer otro circuito reutilizamos el sumador de 4 bits y le agregamos cuatro compuertas XOR y la señal de control `Sel`:

- Cada bit de `B` pasa por una XOR con `Sel`. Si `Sel = 0`, la XOR deja pasar `B` igual. Si `Sel = 1`, la XOR invierte el bit, y así obtenemos el complemento a 1 de `B`.
- `Sel` también entra como acarreo inicial `Ci` del sumador. Con `Sel = 1` se suma el $+1$ que completa el complemento a 2.

| Sel | Entrada B del sumador | Ci | Operación |
|:---:|:---:|:---:|:---:|
| 0 | B  | 0 | A + B |
| 1 | ~B | 1 | A − B |

Diagrama de bloques:

```mermaid
flowchart LR
    B(["B[3:0]"]) --> X["4 compuertas XOR"]
    Sel([Sel]) --> X
    A(["A[3:0]"]) --> S["sumador4bit"]
    X -- "Bx[3:0]" --> S
    Sel -- Ci --> S
    S --> So(["So[3:0]"])
    S --> Co([Co])
```

En la resta, el acarreo final nos indica el signo:

- `Co = 1`: el resultado es positivo o cero.
- `Co = 0`: el resultado es negativo y está en complemento a 2.

**Ejemplo 1:** $7 - 5$

$$0111 + 1010 + 1 = 1\,0010$$

`Co = 1` y `So = 0010` = 2.

**Ejemplo 2:** $3 - 7$

$$0011 + 1000 + 1 = 0\,1100$$

`Co = 0` y `So = 1100`, que es −4 en complemento a 2.

### 4.2 Descripción (`parte2/sumador_restador.v`)

```verilog
module sumador_restador(
    input  [3:0] A,     // minuendo (o primer sumando)
    input  [3:0] B,     // sustraendo (o segundo sumando)
    input        Sel,   // 0 = suma, 1 = resta
    output [3:0] So,    // resultado
    output       Co     // acarreo final
);

    wire [3:0] Bx;   // lo que de verdad le entra al sumador: B o ~B

    // Pasamos cada bit de B por una XOR con Sel.
    // Si Sel = 0 la XOR deja B igual; si Sel = 1 lo invierte
    // y asi obtenemos el complemento a 1.
    xor x0 (Bx[0], B[0], Sel);
    xor x1 (Bx[1], B[1], Sel);
    xor x2 (Bx[2], B[2], Sel);
    xor x3 (Bx[3], B[3], Sel);

    // Conectamos Sel al acarreo inicial: en la resta eso suma el +1
    // que falta para completar el complemento a 2.
    sumador4bit s4 (.A(A), .B(Bx), .Ci(Sel), .So(So), .Co(Co));

endmodule
```

- Las cuatro XOR las pusimos como primitivas, una por cada bit de `B`.
- Instanciamos el mismo `sumador4bit` de la parte 1. A su entrada `B` le llega `Bx` y a su entrada `Ci` le llega `Sel`.

---

## 5. Reto: control térmico de la caldera

### 5.1 Análisis

Las entradas son la temperatura medida `T[3:0]`, la temperatura objetivo `L[3:0]` y la señal `Sel`. Tomamos las temperaturas como números sin signo de 4 bits (0 a 15).

Usamos el sumador/restador con `Sel = 1` para calcular:

$$R = T - L$$

Para saber el estado del proceso no usamos comparadores, solo las salidas del sumador/restador:

- **Signo de R:** como vimos en la parte 2, en la resta `Co = 0` cuando $T < L$ (resultado negativo) y `Co = 1` cuando $T \ge L$.
- **R = 0:** `R` es cero cuando sus cuatro bits son 0. Lo detectamos con una NOR de los bits:

$$cero = \overline{R_3 + R_2 + R_1 + R_0}$$

Con esas dos señales armamos la tabla del sistema:

| Condición | R | Co | cero | PERFECT_LED | PROCESS_LED | BURN_LED |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| T < L | R < 0 | 0 | 0 | 0 | 1 | 0 |
| T = L | R = 0 | 1 | 1 | 1 | 0 | 0 |
| T > L | R > 0 | 1 | 0 | 0 | 0 | 1 |

De la tabla sacamos las ecuaciones. Agregamos `Sel` en cada una porque con `Sel = 0` el circuito suma y la comparación no vale; en ese caso dejamos los tres LEDs apagados:

$$PERFECT\_LED = Sel \cdot cero$$

$$PROCESS\_LED = Sel \cdot \overline{C_o}$$

$$BURN\_LED = Sel \cdot C_o \cdot \overline{cero}$$

Diagrama de bloques del sistema:

```mermaid
flowchart LR
    T(["T[3:0]"]) -- A --> SR["sumador_restador"]
    L(["L[3:0]"]) -- B --> SR
    Sel([Sel]) --> SR
    SR -- "R[3:0]" --> NOR["NOR de 4 entradas"]
    NOR -- cero --> P["AND: Sel · cero"]
    SR -- Co --> NC["NOT"]
    NC --> Q["AND: Sel · /Co"]
    SR -- Co --> K["AND: Sel · Co · /cero"]
    NOR -- cero --> NZ["NOT"]
    NZ --> K
    Sel --> P
    Sel --> Q
    Sel --> K
    P --> PL([PERFECT_LED])
    Q --> QL([PROCESS_LED])
    K --> BL([BURN_LED])
```

### 5.2 Descripción (`parte2/caldera.v`)

```verilog
module caldera(
    input  [3:0] T,      // temperatura medida por el sensor
    input  [3:0] L,      // temperatura objetivo
    input        Sel,    // lo dejamos en 1 para que el circuito reste
    output PERFECT_LED,
    output PROCESS_LED,
    output BURN_LED
);

    wire [3:0] R;    // resultado de T - L
    wire Co;         // nos dice el signo de la resta
    wire cero;       // vale 1 cuando R = 0000

    // Usamos el sumador/restador de la parte 2: T va en A y L en B
    sumador_restador sr (.A(T), .B(L), .Sel(Sel), .So(R), .Co(Co));

    // R es cero cuando ninguno de sus bits vale 1 (una NOR de los 4 bits)
    assign cero = ~(R[3] | R[2] | R[1] | R[0]);

    // Agregamos Sel en las tres salidas porque con Sel = 0 el
    // circuito suma y la comparacion no tiene sentido; en ese caso
    // dejamos todos los LEDs apagados.
    assign PERFECT_LED = Sel & cero;          // R = 0
    assign PROCESS_LED = Sel & ~Co;           // Co = 0 -> R negativo
    assign BURN_LED    = Sel & Co & ~cero;    // Co = 1 y R no es cero -> R positivo

endmodule
```

Con esto cumplimos las restricciones del reto: usamos el sumador/restador de la parte 2, no usamos comparadores (`<`, `>`, `==`) ni microcontroladores, y lo único que agregamos es lógica combinacional (una NOR y tres AND).

---

## 6. Simulación

Simulamos cada módulo con Icarus Verilog. En los testbenches aplicamos varias combinaciones de entrada, mostramos los resultados en la consola con `$monitor` y guardamos las formas de onda en un archivo `.vcd` para verlas en GTKWave.

### 6.1 Sumador de 1 bit

Con `sumador1bit_tb.v` probamos las 8 combinaciones en las dos versiones (operadores y primitivas) al mismo tiempo.

```bash
cd parte1
iverilog -o sim1 sumador1bit.v sumador1bit_prim.v sumador1bit_tb.v
vvp sim1
gtkwave sumador1bit_tb.vcd
```

Salida en consola:

```
A B Ci | Co So | Co_p So_p
0 0 0  | 0  0  | 0    0
0 0 1  | 0  1  | 0    1
0 1 0  | 0  1  | 0    1
0 1 1  | 1  0  | 1    0
1 0 0  | 0  1  | 0    1
1 0 1  | 1  0  | 1    0
1 1 0  | 1  0  | 1    0
1 1 1  | 1  1  | 1    1
```

Las dos versiones dieron exactamente la tabla de verdad de la sección 2.1.

![Simulación sumador 1 bit](figs/sim_sumador1bit.png)

### 6.2 Sumador de 4 bits

```bash
cd parte1
iverilog -o sim4 sumador1bit.v sumador4bit.v sumador4bit_tb.v
vvp sim4
gtkwave sumador4bit_tb.vcd
```

Salida en consola:

```
 A    B   Ci | Co  So   | decimal
0000 0000  0 | 0  0000 |  0 +  0 + 0 =  0
0011 0100  0 | 0  0111 |  3 +  4 + 0 =  7
0101 0011  0 | 0  1000 |  5 +  3 + 0 =  8
0111 1000  0 | 0  1111 |  7 +  8 + 0 = 15
0110 1001  1 | 1  0000 |  6 +  9 + 1 = 16
1111 0001  0 | 1  0000 | 15 +  1 + 0 = 16
1100 1010  0 | 1  0110 | 12 + 10 + 0 = 22
1111 1111  1 | 1  1111 | 15 + 15 + 1 = 31
```

En todos los casos `{Co, So}` dio igual a `A + B + Ci`. En el caso `15 + 1` se ve el acarreo pasando por las cuatro etapas.

![Simulación sumador 4 bits](figs/sim_sumador4bit.png)

### 6.3 Sumador/restador

```bash
cd parte2
iverilog -o simsr sumador1bit.v sumador4bit.v sumador_restador.v sumador_restador_tb.v
vvp simsr
gtkwave sumador_restador_tb.vcd
```

Salida en consola:

```
 A    B   Sel | Co  So
0011 0100  0  | 0  0111
1001 0101  0  | 0  1110
1111 0001  0  | 1  0000
0111 0101  1  | 1  0010
0011 0111  1  | 0  1100
1001 1001  1  | 1  0000
1111 0001  1  | 1  1110
0000 0001  1  | 0  1111
```

| Operación | Co | So | Resultado |
|---|:---:|:---:|---|
| 3 + 4 | 0 | 0111 | 7 |
| 9 + 5 | 0 | 1110 | 14 |
| 15 + 1 | 1 | 0000 | 16 |
| 7 − 5 | 1 | 0010 | 2 (positivo) |
| 3 − 7 | 0 | 1100 | −4 (negativo, complemento a 2) |
| 9 − 9 | 1 | 0000 | 0 |
| 15 − 1 | 1 | 1110 | 14 (positivo) |
| 0 − 1 | 0 | 1111 | −1 (negativo, complemento a 2) |

Los resultados coinciden con los ejemplos de la guía ($7-5=2$ y $3-7=-4$).

![Simulación sumador/restador](figs/sim_sumador_restador.png)

### 6.4 Reto de la caldera

Fijamos la temperatura objetivo en `L = 10` y probamos temperaturas por debajo, igual y por encima. También probamos los extremos y el caso `Sel = 0`.

```bash
cd parte2
iverilog -o simc sumador1bit.v sumador4bit.v sumador_restador.v caldera.v caldera_tb.v
vvp simc
gtkwave caldera_tb.vcd
```

Salida en consola:

```
 T    L   Sel | R    | PERFECT PROCESS BURN
0110 1010  1  | 1100 |    0       1      0
1010 1010  1  | 0000 |    1       0      0
1101 1010  1  | 0011 |    0       0      1
0000 1010  1  | 0110 |    0       1      0
1111 1010  1  | 0101 |    0       0      1
0000 0000  1  | 0000 |    1       0      0
1110 1111  1  | 1111 |    0       1      0
1010 1010  0  | 0100 |    0       0      0
```

| T | L | Estado esperado | LED encendido |
|:---:|:---:|---|---|
| 6 | 10 | en fabricación | PROCESS_LED |
| 10 | 10 | condición ideal | PERFECT_LED |
| 13 | 10 | quemado | BURN_LED |
| 0 | 10 | en fabricación | PROCESS_LED |
| 15 | 10 | quemado | BURN_LED |
| 0 | 0 | condición ideal | PERFECT_LED |
| 14 | 15 | en fabricación | PROCESS_LED |
| 10 | 10 (Sel = 0) | no se compara | ninguno |

Con `Sel = 1` siempre se enciende un solo LED, y es el del estado esperado.

![Simulación caldera](figs/sim_caldera.png)

---

## 7. Implementación en la FPGA

### 7.1 Tarjeta y dispositivo

Nuestra tarjeta es la CoreEP4CE6 de Waveshare montada sobre la base DVK601. El chip es un Cyclone IV **EP4CE6E22C8**, así que ese fue el dispositivo que escogimos en el asistente de nuevo proyecto de Quartus (el tutorial del curso usa `EP4CE10E22C8`, que es el chip de otra versión de la tarjeta). Para que apareciera en la lista tuvimos que instalar el soporte de Cyclone IV en Quartus.

### 7.2 Periféricos y montaje

Quisimos usar la menor cantidad de componentes externos, para tener poco cableado y menos puntos de falla:

- **Entradas A y B (o T y L):** un DIP switch de 8 interruptores en la protoboard. Un lado de cada interruptor va a un pin de la FPGA, por los conectores de la DVK601, y el otro lado va a GND de la tarjeta. No pusimos resistencias: en Quartus activamos la resistencia de *pull-up* interna de esos pines (*Weak Pull-Up Resistor*). Así el pin lee 1 con el interruptor abierto y 0 con el interruptor en ON.
- **Entrada Ci (o Sel):** un DIP switch de 2 interruptores, conectado de la misma forma (pin de la FPGA, interruptor y GND, con *pull-up* interna). Usamos uno de sus dos interruptores.
- **Salidas:** los LEDs L1–L4 de la CoreEP4CE6, que encienden cuando el pin está en 0. Solo para el acarreo `Co` del sumador de 4 bits y del sumador/restador usamos un LED verde externo (pin → resistencia de 330 Ω → LED → GND), porque esos diseños tienen 5 salidas y la tarjeta solo trae 4 LEDs.

En total, los periféricos externos son dos DIP switch, un LED y una resistencia. Todas las pruebas las hicimos con el mismo montaje, sin mover cables: cada diseño usa solo los interruptores y LEDs que necesita.

Primero habíamos armado los interruptores con una resistencia de *pull-down* cada uno y con VCC de la tarjeta, pero las entradas no nos respondían y había demasiados cables. Por eso pasamos al montaje de arriba, que no necesita VCC ni resistencias en las entradas.

### 7.3 Módulos top

Los módulos de diseño (`sumador1bit`, `sumador4bit`, `sumador_restador` y `caldera`) son los mismos que simulamos. Como los interruptores y los LEDs de la tarjeta trabajan con lógica negada, para cada prueba hicimos un módulo top que instancia el diseño y niega las entradas y las salidas. Así, interruptor en ON = 1 y LED encendido = 1. El LED verde externo enciende con 1, así que la salida `Co` va directa, sin negar.

| Top | Diseño que instancia | Entradas | Salidas |
|---|---|---|---|
| `parte1/top_sumador1bit.v` | `sumador1bit` (o `sumador1bit_prim`) | `sw_a`, `sw_b`, `boton_ci` | `led[1:0]` = L1 (So), L2 (Co) |
| `parte1/top_sumador4bit.v` | `sumador4bit` | `sw_a[3:0]`, `sw_b[3:0]`, `boton_ci` | `led[3:0]` = So, `Co` = LED verde |
| `parte2/top_sumador_restador.v` | `sumador_restador` | `sw_a[3:0]`, `sw_b[3:0]`, `boton_sel` | `led[3:0]` = So, `Co` = LED verde |
| `parte2/top_caldera.v` | `caldera` | `sw_t[3:0]`, `sw_l[3:0]`, `boton_sel` | `led[2:0]` = L1 (PERFECT), L2 (PROCESS), L3 (BURN) |

En los tops, la señal de Ci o Sel se llama `boton_ci` o `boton_sel`, y en el montaje va al interruptor del DIP de 2 posiciones.

Por ejemplo, el top del sumador de 4 bits:

```verilog
module top_sumador4bit(
    input  [3:0] sw_a,      // interruptores 1 a 4 (A)
    input  [3:0] sw_b,      // interruptores 5 a 8 (B)
    input        boton_ci,  // interruptor de Ci
    output [3:0] led,       // LEDs L1-L4 de la tarjeta
    output       Co         // LED verde de la protoboard
);
    wire [3:0] So;   // aqui recibimos la suma del sumador
    // Usamos el mismo sumador que simulamos antes
    sumador4bit s4 (.A(~sw_a), .B(~sw_b), .Ci(~boton_ci), .So(So), .Co(Co));
    // Negamos porque los LEDs de la tarjeta son activos en bajo
    assign led = ~So;
endmodule
```

Los otros tres tops siguen la misma idea.

### 7.4 Asignación de pines

Usamos el estándar de E/S *3.3-V LVTTL* en todos los pines y pusimos *Weak Pull-Up Resistor* en *On* en todas las entradas. Los pines de los LEDs L1–L4 los tomamos de la documentación de Waveshare para la CoreEP4CE6. Los de los interruptores y el LED verde son los pines de los conectores donde llevamos cada cable.

| Conexión | Pin FPGA | top_sumador1bit | top_sumador4bit | top_sumador_restador | top_caldera |
|---|:---:|:---:|:---:|:---:|:---:|
| Interruptor 1 | PIN_54 | sw_a | sw_a[0] | sw_a[0] | sw_t[0] |
| Interruptor 2 | PIN_51 | | sw_a[1] | sw_a[1] | sw_t[1] |
| Interruptor 3 | PIN_50 | | sw_a[2] | sw_a[2] | sw_t[2] |
| Interruptor 4 | PIN_59 | | sw_a[3] | sw_a[3] | sw_t[3] |
| Interruptor 5 | PIN_64 | sw_b | sw_b[0] | sw_b[0] | sw_l[0] |
| Interruptor 6 | PIN_66 | | sw_b[1] | sw_b[1] | sw_l[1] |
| Interruptor 7 | PIN_68 | | sw_b[2] | sw_b[2] | sw_l[2] |
| Interruptor 8 | PIN_70 | | sw_b[3] | sw_b[3] | sw_l[3] |
| Interruptor del DIP de 2 posiciones | PIN_72 | boton_ci | boton_ci | boton_sel | boton_sel |
| LED L1 de la CoreEP4CE6 | PIN_3 | led[0] | led[0] | led[0] | led[0] |
| LED L2 de la CoreEP4CE6 | PIN_7 | led[1] | led[1] | led[1] | led[1] |
| LED L3 de la CoreEP4CE6 | PIN_10 | | led[2] | led[2] | led[2] |
| LED L4 de la CoreEP4CE6 | PIN_11 | | led[3] | led[3] | |
| LED verde externo | PIN_74 | | Co | Co | |

### 7.5 Flujo en Quartus

Seguimos el tutorial de Quartus del curso, dentro de la máquina virtual:

1. *File → New Project Wizard*: hicimos un proyecto vacío por cada top, todos con el dispositivo `EP4CE6E22C8`. En `parte1` quedaron `top_sumador1bit` y `top_sumador4bit`, y en `parte2` quedaron `top_sumador_restador` y `top_caldera`. A cada proyecto le agregamos solo los `.v` que usa, sin los testbenches.
2. Empezamos por el sumador de 4 bits. Corrimos *Analysis & Synthesis* y asignamos los pines en el *Pin Planner*: la columna *Location*, el *I/O Standard* y la columna *Weak Pull-Up Resistor*, que agregamos con *Customize Columns*.
3. Como los cuatro diseños usan el mismo montaje, en los otros tres proyectos no volvimos a escribir los pines uno por uno. Copiamos las líneas de asignación del archivo `top_sumador4bit.qsf` al `.qsf` de cada proyecto, cambiando el nombre de las señales cuando era distinto (por ejemplo `sw_a` por `sw_t` en la caldera) y dejando por fuera las salidas que ese diseño no usa. Las líneas quedan así:

```
set_location_assignment PIN_54 -to sw_t[0]
set_instance_assignment -name IO_STANDARD "3.3-V LVTTL" -to sw_t[0]
set_instance_assignment -name WEAK_PULL_UP_RESISTOR ON -to sw_t[0]
```

4. Corrimos *Compile Design* y revisamos en el *Compilation Report* (*Fitter → Resource Section → Input Pins* y *Output Pins*) que cada señal hubiera quedado en el pin que asignamos.
5. Programamos la FPGA con el USB-Blaster en modo JTAG. Dentro de la máquina virtual el *Programmer* gráfico se quedaba detenido, así que lo hicimos desde la terminal con `quartus_pgm`, que es el mismo Programmer en línea de comandos:

```bash
jtagconfig
quartus_pgm -c "USB-Blaster [1-2]" -m jtag -o "p;output_files/top_sumador4bit.sof"
```

`jtagconfig` nos muestra si el USB-Blaster y la FPGA están conectados, y con `quartus_pgm` cargamos el `.sof` de cada proyecto.

Algunos problemas que tuvimos en el camino:

- Al principio el Cyclone IV no aparecía en la lista de dispositivos; tuvimos que instalar el soporte de esa familia.
- Cuando `jtagconfig` respondía *No JTAG hardware available*, el USB-Blaster no estaba conectado a la máquina virtual. Lo conectamos en VirtualBox desde *Devices → USB → Altera USB-Blaster*.
- En una referencia que consultamos, el LED L1 aparecía en el PIN_28. Con ese pin L1 nunca encendía; en la documentación de Waveshare L1 está en el PIN_3.
- Cargamos una vez el sumador de 4 bits sin el módulo top. Los LEDs L1–L4 mostraban bien la suma, pero el LED verde encendía cuando el resultado no tenía acarreo. Al negar las entradas de un sumador completo se niegan todas sus salidas: en L1–L4 eso se compensaba porque también son activos en bajo, pero el LED verde es activo en alto y quedaba al revés. Con el top, que niega entradas y salidas, todo quedó correcto.

### 7.6 Pruebas en la tarjeta

En todas las pruebas empezamos con los interruptores en OFF y luego subimos los que indica cada tabla.

![Montaje del sumador/restador en la tarjeta](figs/montaje.png)

*Figura: montaje del sumador/restador de 4 bits.*

**Video de funcionamiento:** _PENDIENTE: pegar aquí el enlace_

**Sumador de 1 bit** (interruptor 1 = A, interruptor 5 = B, interruptor del DIP de 2 posiciones = Ci):

| Interruptores en ON | A + B + Ci | L2 (Co) | L1 (So) |
|---|:---:|:---:|:---:|
| 1 | 1 + 0 + 0 = 01 | apagado | encendido |
| 1 y 5 | 1 + 1 + 0 = 10 | encendido | apagado |
| 1, 5 y Ci | 1 + 1 + 1 = 11 | encendido | encendido |

Hicimos la misma prueba cambiando en el top la instancia `sumador1bit` por `sumador1bit_prim`, y dio igual. Además, al programar vimos que el archivo `.sof` tenía el mismo checksum en las dos versiones: como las dos descripciones dan la misma función lógica, Quartus las implementa igual dentro de la FPGA.

**Sumador de 4 bits** (interruptores 1–4 = A0–A3, 5–8 = B0–B3, interruptor del DIP de 2 posiciones = Ci):

| Interruptores en ON | Operación | LEDs L4 L3 L2 L1 (So) | LED verde (Co) |
|---|---|:---:|:---:|
| ninguno | 0 + 0 + 0 = 0 | 0000 | apagado |
| 1 | 1 + 0 + 0 = 1 | 0001 | apagado |
| 1 y 5 | 1 + 1 + 0 = 2 | 0010 | apagado |
| 4 y 8 | 8 + 8 + 0 = 16 | 0000 | encendido |
| Ci | 0 + 0 + 1 = 1 | 0001 | apagado |
| 1 a 8 y Ci | 15 + 15 + 1 = 31 | 1111 | encendido |

**Sumador/restador** (interruptor del DIP de 2 posiciones = Sel: OFF suma, ON resta):

| Interruptores en ON | Sel | Operación | LEDs L4 L3 L2 L1 (So) | LED verde (Co) |
|---|:---:|---|:---:|:---:|
| 1 y 5 | 0 | 1 + 1 = 2 | 0010 | apagado |
| 1, 3, 5 y 6 | 1 | 5 − 3 = 2 | 0010 | encendido (positivo) |
| 1, 2, 5 y 7 | 1 | 3 − 5 = −2 | 1110 | apagado (negativo) |

En la última prueba, `1110` es −2 en complemento a 2.

**Caldera** (interruptores 1–4 = T, 5–8 = L, interruptor del DIP de 2 posiciones = Sel):

| Interruptores en ON | Sel | T | L | Estado | LED encendido |
|---|:---:|:---:|:---:|---|---|
| 1, 3, 5 y 7 | 1 | 5 | 5 | condición ideal | L1 (PERFECT_LED) |
| 1, 2, 5 y 7 | 1 | 3 | 5 | en fabricación | L2 (PROCESS_LED) |
| 1, 3, 5 y 6 | 1 | 5 | 3 | quemado | L3 (BURN_LED) |
| 1, 3, 5 y 6 | 0 | 5 | 3 | no se compara | ninguno |

---

## 8. Conclusiones

- Describimos el sumador completo de 1 bit con operadores lógicos y con primitivas. Las dos versiones dieron la misma tabla de verdad en la simulación, aunque usan formas distintas (pero equivalentes) de la ecuación del acarreo.
- Al instanciar el sumador de 1 bit cuatro veces obtuvimos el sumador de 4 bits sin volver a escribir la lógica. Conectar los puertos por nombre nos ayudó a no equivocarnos con los acarreos.
- Con cuatro compuertas XOR y la señal `Sel` conectada al acarreo inicial, el mismo sumador también resta, gracias al complemento a 2.
- En la resta, el acarreo de salida nos dice si el resultado es positivo o negativo. Junto con la detección de cero, eso nos bastó para resolver el reto de la caldera sin comparadores.
- Simular antes de programar la tarjeta nos permitió revisar todos los casos rápido. Cuando algo falló en la tarjeta, sabíamos que el problema estaba en el montaje o en los pines, no en el diseño.
- Reducir los periféricos externos (pull-up interna y LEDs de la tarjeta) nos dejó un montaje más sencillo y con menos fallas de cableado. Con el mismo montaje probamos los cuatro diseños sin mover ningún cable.
