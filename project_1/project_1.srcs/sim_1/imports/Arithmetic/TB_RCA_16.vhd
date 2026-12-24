library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_RCA_16 is
end TB_RCA_16;

architecture Behavioral of TB_RCA_16 is

    component RCA_16
        Port (
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            C_in     : in  STD_LOGIC;
            S        : out STD_LOGIC_VECTOR (15 downto 0);
            C_out    : out STD_LOGIC;
            Overflow : out STD_LOGIC
        );
    end component;

    signal A_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal B_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal C_in_tb     : STD_LOGIC := '0';
    signal S_tb        : STD_LOGIC_VECTOR (15 downto 0);
    signal C_out_tb    : STD_LOGIC;
    signal Overflow_tb : STD_LOGIC;

begin

    UUT : RCA_16
        port map (
            A        => A_tb,
            B        => B_tb,
            C_in     => C_in_tb,
            S        => S_tb,
            C_out    => C_out_tb,
            Overflow => Overflow_tb
        );

    stim_proc : process
        procedure check_case (
            a_val   : STD_LOGIC_VECTOR (15 downto 0);
            b_val   : STD_LOGIC_VECTOR (15 downto 0);
            cin_val : STD_LOGIC;
            exp_s   : STD_LOGIC_VECTOR (15 downto 0);
            exp_c   : STD_LOGIC;
            exp_v   : STD_LOGIC;
            label_s : string
        ) is
        begin
            A_tb    <= a_val;
            B_tb    <= b_val;
            C_in_tb <= cin_val;
            wait for 20 ns;
            assert (S_tb = exp_s and C_out_tb = exp_c and Overflow_tb = exp_v)
                report "TB_RCA_16 failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case(x"0000", x"0000", '0', x"0000", '0', '0', "0 + 0 + 0");
        check_case(x"FFFF", x"0000", '1', x"0000", '1', '0', "full carry propagation FFFF + 0 + 1");
        check_case(x"FFFF", x"0001", '0', x"0000", '1', '0', "FFFF + 1 + 0");
        check_case(x"7FFF", x"0001", '0', x"8000", '0', '1', "32767 + 1 positive overflow");
        check_case(x"7FFF", x"0000", '1', x"8000", '0', '1', "32767 + 0 + 1 positive overflow");
        check_case(x"8000", x"FFFF", '0', x"7FFF", '1', '1', "-32768 + -1 negative overflow");
        check_case(x"8000", x"8000", '0', x"0000", '1', '1', "-32768 + -32768 negative overflow");
        check_case(x"7FFF", x"8000", '0', x"FFFF", '0', '0', "32767 + -32768 no overflow");
        check_case(x"AAAA", x"5555", '0', x"FFFF", '0', '0', "AAAA + 5555 + 0");
        check_case(x"AAAA", x"5555", '1', x"0000", '1', '0', "AAAA + 5555 + 1");
        check_case(x"1234", x"4321", '0', x"5555", '0', '0', "1234 + 4321 + 0");

        report "TB_RCA_16 completed successfully" severity note;
        wait;
    end process;

end Behavioral;
