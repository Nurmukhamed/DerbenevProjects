Internals
The component count for this remote is as follows: 
1 IC D6124A B01 (NEC)3 resistors, surface mounted
5 surface mounted capacitors
2 surface mounted transistors
1 IR LED
3 Dual package diodes




Externals

The Onkyo controller is a major function controller, meaning most of the functions are left on the components themselves except for the few you need to enjoy a song. It will communicate with any Onkyo tuner, tape player, or CD player, and will generate 11 functions through the use of 18 buttons, that's .61 functions per button. The Onkyo is the smallest of our sample group wit an area of 60cm2 giving it a ratio of buttons to area of .3. 
This remote is very small because it does not have very many buttons. This makes it very easy to learn and use. The layout is such that the cassette player functions are on top, the CD controls are on the bottom, and the two are separated by the cursor controls in the middle. These cursor controls are laid out in a logical manner such that there is a lot of space between the buttons which not only acts to make the function of controlling the cursor easier, but also serves to break up the tape functions from the CD.


Performance

The Onkyo remote control is based on the Space-Coding scheme. It is a 32-bit code sent on a 39.2 kHz IR wave. The signal is started by a header which is pulse for 16T followed by a space for 8T where T is 550 us. Following the header is the address and the command which consists of logical zeros and logical ones. Logical ones are represented by a T pulse followed by a 3T space. Logical zeroes are represented by a T pulse followed by a T space. As long as the button is depressed this command will continue to repeat. When the button is released the remote sends a stop command represented by a 16T pulse followed by a 4T space followed by a T pulse. The space between each transmission is 95 ms.
The Onkyo had an IR intensity of between .07uWatts and .08uWatts. This intensity measurement was taken by aiming the remote directly at the photo sensor at a 10cm distance. The Onkyo's horizontal angle of effectiveness was about 75degrees and it's verticle angle of effectiveness is about 60 degrees. Overall the Onkyo had both excellent intensity and angles of effectiveness.

Last updated: December 3, 1995 
