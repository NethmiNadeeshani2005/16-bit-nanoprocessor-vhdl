library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Reg_Bank is
    Port (
        Write_Addr : in  STD_LOGIC_VECTOR (2 downto 0);
        WE         : in  STD_LOGIC;
        Clk        : in  STD_LOGIC;
        Res        : in  STD_LOGIC;
        D          : in  STD_LOGIC_VECTOR (15 downto 0);
        Q0         : out STD_LOGIC_VECTOR (15 downto 0);
        Q1         : out STD_LOGIC_VECTOR (15 downto 0);
        Q2         : out STD_LOGIC_VECTOR (15 downto 0);
        Q3         : out STD_LOGIC_VECTOR (15 downto 0);
        Q4         : out STD_LOGIC_VECTOR (15 downto 0);
        Q5         : out STD_LOGIC_VECTOR (15 downto 0);
        Q6         : out STD_LOGIC_VECTOR (15 downto 0);
        Q7         : out STD_LOGIC_VECTOR (15 downto 0)
    );
end Reg_Bank;

architecture Behavioral of Reg_Bank is

    component Decoder_3_to_8
        Port (
            I  : in  STD_LOGIC_VECTOR (2 downto 0);
            Y0 : out STD_LOGIC;
            Y1 : out STD_LOGIC;
            Y2 : out STD_LOGIC;
            Y3 : out STD_LOGIC;
            Y4 : out STD_LOGIC;
            Y5 : out STD_LOGIC;
            Y6 : out STD_LOGIC;
            Y7 : out STD_LOGIC
        );
    end component;

    component Reg_16
        Port (
            En  : in  STD_LOGIC;
            Clk : in  STD_LOGIC;
            Res : in  STD_LOGIC;
            D   : in  STD_LOGIC_VECTOR (15 downto 0);
            Q   : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    signal dec_y0 : STD_LOGIC;
    signal dec_y1 : STD_LOGIC;
    signal dec_y2 : STD_LOGIC;
    signal dec_y3 : STD_LOGIC;
    signal dec_y4 : STD_LOGIC;
    signal dec_y5 : STD_LOGIC;
    signal dec_y6 : STD_LOGIC;
    signal dec_y7 : STD_LOGIC;

    signal en1 : STD_LOGIC;
    signal en2 : STD_LOGIC;
    signal en3 : STD_LOGIC;
    signal en4 : STD_LOGIC;
    signal en5 : STD_LOGIC;
    signal en6 : STD_LOGIC;
    signal en7 : STD_LOGIC;

begin

    U_Decoder : Decoder_3_to_8
        port map (
            I  => Write_Addr,
            Y0 => dec_y0,
            Y1 => dec_y1,
            Y2 => dec_y2,
            Y3 => dec_y3,
            Y4 => dec_y4,
            Y5 => dec_y5,
            Y6 => dec_y6,
            Y7 => dec_y7
        );

    Q0 <= (others => '0');

    en1 <= dec_y1 and WE;
    en2 <= dec_y2 and WE;
    en3 <= dec_y3 and WE;
    en4 <= dec_y4 and WE;
    en5 <= dec_y5 and WE;
    en6 <= dec_y6 and WE;
    en7 <= dec_y7 and WE;

    R1 : Reg_16 port map (En => en1, Clk => Clk, Res => Res, D => D, Q => Q1);
    R2 : Reg_16 port map (En => en2, Clk => Clk, Res => Res, D => D, Q => Q2);
    R3 : Reg_16 port map (En => en3, Clk => Clk, Res => Res, D => D, Q => Q3);
    R4 : Reg_16 port map (En => en4, Clk => Clk, Res => Res, D => D, Q => Q4);
    R5 : Reg_16 port map (En => en5, Clk => Clk, Res => Res, D => D, Q => Q5);
    R6 : Reg_16 port map (En => en6, Clk => Clk, Res => Res, D => D, Q => Q6);
    R7 : Reg_16 port map (En => en7, Clk => Clk, Res => Res, D => D, Q => Q7);

end Behavioral;
