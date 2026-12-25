library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Branch_Control is
end TB_Branch_Control;

architecture Behavioral of TB_Branch_Control is

    component Branch_Control
        Port (
            Branch_En    : in  STD_LOGIC;
            Branch_Type  : in  STD_LOGIC;
            Op_A         : in  STD_LOGIC_VECTOR (15 downto 0);
            Op_B         : in  STD_LOGIC_VECTOR (15 downto 0);
            Branch_Taken : out STD_LOGIC
        );
    end component;

    signal Branch_En_tb    : STD_LOGIC := '0';
    signal Branch_Type_tb  : STD_LOGIC := '0';
    signal Op_A_tb         : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Op_B_tb         : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Branch_Taken_tb : STD_LOGIC;

begin

    UUT : Branch_Control
        port map (
            Branch_En    => Branch_En_tb,
            Branch_Type  => Branch_Type_tb,
            Op_A         => Op_A_tb,
            Op_B         => Op_B_tb,
            Branch_Taken => Branch_Taken_tb
        );

    stim_proc : process
        procedure check_case (
            en      : STD_LOGIC;
            btype   : STD_LOGIC;
            a_val   : STD_LOGIC_VECTOR (15 downto 0);
            b_val   : STD_LOGIC_VECTOR (15 downto 0);
            exp_t   : STD_LOGIC;
            label_s : string
        ) is
        begin
            Branch_En_tb   <= en;
            Branch_Type_tb <= btype;
            Op_A_tb        <= a_val;
            Op_B_tb        <= b_val;
            wait for 20 ns;
            assert (Branch_Taken_tb = exp_t)
                report "TB_Branch_Control failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case('0', '0', x"0005", x"0005", '0', "Disabled even when equal");
        check_case('0', '1', x"FFFF", x"0001", '0', "Disabled even when less");

        check_case('1', '0', x"1234", x"1234", '1', "BEQ taken positive");
        check_case('1', '0', x"8000", x"8000", '1', "BEQ taken -32768");
        check_case('1', '0', x"0005", x"0006", '0', "BEQ not taken");

        check_case('1', '1', x"0003", x"0007", '1', "BLT taken 3 < 7");
        check_case('1', '1', x"0007", x"0003", '0', "BLT not taken 7 < 3");
        check_case('1', '1', x"0005", x"0005", '0', "BLT not taken equal");
        check_case('1', '1', x"FFFF", x"0001", '1', "BLT taken signed -1 < +1");
        check_case('1', '1', x"0001", x"FFFF", '0', "BLT not taken +1 < -1");
        check_case('1', '1', x"8000", x"7FFF", '1', "BLT taken -32768 < +32767");

        report "TB_Branch_Control completed successfully" severity note;
        wait;
    end process;

end Behavioral;
