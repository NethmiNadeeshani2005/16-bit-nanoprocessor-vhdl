library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Logic_Unit is
end TB_Logic_Unit;

architecture Behavioral of TB_Logic_Unit is

    component Logic_Unit
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            Op       : in  STD_LOGIC_VECTOR (1 downto 0);
            Result   : out STD_LOGIC_VECTOR (15 downto 0);
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC
        );
    end component;

    signal A_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal B_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Op_tb       : STD_LOGIC_VECTOR (1 downto 0) := "00";
    signal Result_tb   : STD_LOGIC_VECTOR (15 downto 0);
    signal Zero_tb     : STD_LOGIC;
    signal Negative_tb : STD_LOGIC;

begin

    UUT : Logic_Unit
        port map (
            A        => A_tb,
            B        => B_tb,
            Op       => Op_tb,
            Result   => Result_tb,
            Zero     => Zero_tb,
            Negative => Negative_tb
        );

    stim_proc : process
        procedure check_case (
            op_val  : STD_LOGIC_VECTOR (1 downto 0);
            a_val   : STD_LOGIC_VECTOR (15 downto 0);
            b_val   : STD_LOGIC_VECTOR (15 downto 0);
            exp_res : STD_LOGIC_VECTOR (15 downto 0);
            exp_z   : STD_LOGIC;
            exp_n   : STD_LOGIC;
            label_s : string
        ) is
        begin
            Op_tb <= op_val;
            A_tb  <= a_val;
            B_tb  <= b_val;
            wait for 20 ns;
            assert (Result_tb = exp_res and Zero_tb = exp_z and Negative_tb = exp_n)
                report "TB_Logic_Unit failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case("00", x"F0F0", x"3C3C", x"3030", '0', '0', "AND F0F0 & 3C3C");
        check_case("00", x"AAAA", x"5555", x"0000", '1', '0', "AND zero result");
        check_case("00", x"FFFF", x"8001", x"8001", '0', '1', "AND negative MSB");

        check_case("01", x"F0F0", x"0F0F", x"FFFF", '0', '1', "OR F0F0 | 0F0F");
        check_case("01", x"0000", x"0000", x"0000", '1', '0', "OR zero result");
        check_case("01", x"1234", x"0001", x"1235", '0', '0', "OR positive result");

        check_case("10", x"F0F0", x"3C3C", x"CCCC", '0', '1', "XOR F0F0 ^ 3C3C");
        check_case("10", x"A5A5", x"A5A5", x"0000", '1', '0', "XOR self-zero");
        check_case("10", x"00FF", x"0F0F", x"0FF0", '0', '0', "XOR positive");

        check_case("11", x"FFFF", x"1234", x"0000", '1', '0', "NOT FFFF -> 0000");
        check_case("11", x"7FFF", x"0000", x"8000", '0', '1', "NOT 7FFF -> 8000");
        check_case("11", x"8000", x"FFFF", x"7FFF", '0', '0', "NOT 8000 -> 7FFF");

        report "TB_Logic_Unit completed successfully" severity note;
        wait;
    end process;

end Behavioral;
