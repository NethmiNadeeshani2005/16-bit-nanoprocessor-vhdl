library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Add_Sub_16 is
end TB_Add_Sub_16;

architecture Behavioral of TB_Add_Sub_16 is

    component Add_Sub_16
        Port (
            Control  : in  STD_LOGIC;
            A        : in  STD_LOGIC_VECTOR (15 downto 0);
            B        : in  STD_LOGIC_VECTOR (15 downto 0);
            S        : out STD_LOGIC_VECTOR (15 downto 0);
            Carry    : out STD_LOGIC;
            Overflow : out STD_LOGIC;
            Zero     : out STD_LOGIC;
            Negative : out STD_LOGIC
        );
    end component;

    signal Control_tb  : STD_LOGIC := '0';
    signal A_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal B_tb        : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal S_tb        : STD_LOGIC_VECTOR (15 downto 0);
    signal Carry_tb    : STD_LOGIC;
    signal Overflow_tb : STD_LOGIC;
    signal Zero_tb     : STD_LOGIC;
    signal Negative_tb : STD_LOGIC;

begin

    UUT : Add_Sub_16
        port map (
            Control  => Control_tb,
            A        => A_tb,
            B        => B_tb,
            S        => S_tb,
            Carry    => Carry_tb,
            Overflow => Overflow_tb,
            Zero     => Zero_tb,
            Negative => Negative_tb
        );

    stim_proc : process
        procedure check_case (
            ctrl_val : STD_LOGIC;
            a_val    : integer;
            b_val    : integer;
            exp_s    : STD_LOGIC_VECTOR (15 downto 0);
            exp_c    : STD_LOGIC;
            exp_v    : STD_LOGIC;
            exp_z    : STD_LOGIC;
            exp_n    : STD_LOGIC;
            label_s  : string
        ) is
        begin
            Control_tb <= ctrl_val;
            A_tb       <= std_logic_vector(to_signed(a_val, 16));
            B_tb       <= std_logic_vector(to_signed(b_val, 16));
            wait for 20 ns;
            assert (S_tb = exp_s and
                    Carry_tb = exp_c and
                    Overflow_tb = exp_v and
                    Zero_tb = exp_z and
                    Negative_tb = exp_n)
                report "TB_Add_Sub_16 failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case('0', 100, 250, std_logic_vector(to_signed(350, 16)), '0', '0', '0', '0', "ADD 100 + 250");
        check_case('0', 0, 0, x"0000", '0', '0', '1', '0', "ADD 0 + 0");
        check_case('0', -10, 3, std_logic_vector(to_signed(-7, 16)), '0', '0', '0', '1', "ADD -10 + 3");
        check_case('0', -1, 1, x"0000", '1', '0', '1', '0', "ADD -1 + 1");
        check_case('0', 32767, 1, x"8000", '0', '1', '0', '1', "ADD 32767 + 1 overflow");
        check_case('0', -32768, -1, x"7FFF", '1', '1', '0', '0', "ADD -32768 + -1 overflow");

        check_case('1', 500, 200, std_logic_vector(to_signed(300, 16)), '1', '0', '0', '0', "SUB 500 - 200");
        check_case('1', 1234, 1234, x"0000", '1', '0', '1', '0', "SUB 1234 - 1234");
        check_case('1', 0, 0, x"0000", '1', '0', '1', '0', "SUB 0 - 0");
        check_case('1', 5, 12, std_logic_vector(to_signed(-7, 16)), '0', '0', '0', '1', "SUB 5 - 12");
        check_case('1', 0, 15, std_logic_vector(to_signed(-15, 16)), '0', '0', '0', '1', "SUB 0 - 15");
        check_case('1', 32767, -1, x"8000", '0', '1', '0', '1', "SUB 32767 - (-1) overflow");
        check_case('1', -32768, 1, x"7FFF", '1', '1', '0', '0', "SUB -32768 - 1 overflow");
        check_case('1', -32768, -32768, x"0000", '1', '0', '1', '0', "SUB -32768 - (-32768)");

        report "TB_Add_Sub_16 completed successfully" severity note;
        wait;
    end process;

end Behavioral;
