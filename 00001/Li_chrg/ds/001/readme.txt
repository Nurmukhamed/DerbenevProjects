Charge Li-ion batteries from ac line voltage
Matt Schindler, Maxim Integrated Products, Sunnyvale, CA

04d21611Li-ion battery chargers must apply constant current when the battery charge is low and constant voltage when the battery charge is high. To avoid battery damage, the tolerance on the applied voltage must be less than 1%. The charger in Figure 1 complies with these requirements.

The circuit converts energy from 120V ac to a regulated voltage or current as necessary to charge two Li-ion cells in series. IC1, a popular controller for offline power-supply applications, operates as a forward converter, producing an isolated, half-wave-rectified battery voltage or current from the full-wave-rectified line voltage. This converter operates at 250 kHz and handles ac inputs from 90 to 135V.

IC2 is a chemistry-independent battery charger. Though designed to drive an external transistor, in this case, it drives the MOC211 optoisolator to control IC1 across the isolation barrier. IC2's internal circuitry sets the battery voltage to 8.4V+0.5%. The 0.1V current-sense resistor, R1, and ISET resistor, R2, set the battery current to 1A+2%. (DI #2161)

