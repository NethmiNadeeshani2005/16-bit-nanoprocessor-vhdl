library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Display_Controller is
end TB_Display_Controller;

architecture Behavioral of TB_Display_Controller is

    component Display_Controller
        Generic (
            REFRESH_BIT : integer := 16
        );
        Port (
            Clk      : in  STD_LOGIC;
            Res      : in  STD_LOGIC;
            Value_In : in  STD_LOGIC_VECTOR (15 downto 0);
            Anode    : out STD_LOGIC_VECTOR (3 downto 0);
            Seg      : out STD_LOGIC_VECTOR (6 downto 0);
            Disp_Ovf : out STD_LOGIC
        );
    end component;

    constant CLK_PERIOD : time := 10 ns;
    constant SEG_0      : STD_LOGIC_VECTOR (6 downto 0) := "1000000";
    constant SEG_1      : STD_LOGIC_VECTOR (6 downto 0) := "1111001";
    constant SEG_2      : STD_LOGIC_VECTOR (6 downto 0) := "0100100";
    constant SEG_3      : STD_LOGIC_VECTOR (6 downto 0) := "0110000";
    constant SEG_4      : STD_LOGIC_VECTOR (6 downto 0) := "0011001";
    constant SEG_9      : STD_LOGIC_VECTOR (6 downto 0) := "0010000";
    constant SEG_MINUS  : STD_LOGIC_VECTOR (6 downto 0) := "0111111";
    constant SEG_BLANK  : STD_LOGIC_VECTOR (6 downto 0) := "1111111";

    signal Clk_tb      : STD_LOGIC := '0';
    signal Res_tb      : STD_LOGIC := '0';
    signal Value_In_tb : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Anode_tb    : STD_LOGIC_VECTOR (3 downto 0);
    signal Seg_tb      : STD_LOGIC_VECTOR (6 downto 0);
    signal Disp_Ovf_tb : STD_LOGIC;
    signal sim_done    : boolean := false;

begin

    UUT : Display_Controller
        generic map (
            REFRESH_BIT => 1
        )
        port map (
            Clk      => Clk_tb,
            Res      => Res_tb,
            Value_In => Value_In_tb,
            Anode    => Anode_tb,
            Seg      => Seg_tb,
            Disp_Ovf => Disp_Ovf_tb
        );

    clk_proc : process
    begin
        while not sim_done loop
            Clk_tb <= '0';
            wait for CLK_PERIOD / 2;
            Clk_tb <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    stim_proc : process
        procedure check_4_digits (
            val_in  : STD_LOGIC_VECTOR (15 downto 0);
            exp_ovf : STD_LOGIC;
            exp_s0  : STD_LOGIC_VECTOR (6 downto 0);
            exp_s1  : STD_LOGIC_VECTOR (6 downto 0);
            exp_s2  : STD_LOGIC_VECTOR (6 downto 0);
            exp_s3  : STD_LOGIC_VECTOR (6 downto 0);
            label_s : string
        ) is
        begin
            wait until falling_edge(Clk_tb);
            Res_tb      <= '1';
            Value_In_tb <= val_in;
            wait until rising_edge(Clk_tb);
            wait for 1 ns;
            assert (Disp_Ovf_tb = exp_ovf and Anode_tb = "1110" and Seg_tb = exp_s0)
                report "TB_Display_Controller failed digit 0: " & label_s
                severity error;

            wait until falling_edge(Clk_tb);
            Res_tb <= '0';
            wait until rising_edge(Clk_tb);
            wait until rising_edge(Clk_tb);
            wait for 1 ns;
            assert (Anode_tb = "1101" and Seg_tb = exp_s1)
                report "TB_Display_Controller failed digit 1: " & label_s
                severity error;

            wait until rising_edge(Clk_tb);
            wait until rising_edge(Clk_tb);
            wait for 1 ns;
            assert (Anode_tb = "1011" and Seg_tb = exp_s2)
                report "TB_Display_Controller failed digit 2: " & label_s
                severity error;

            wait until rising_edge(Clk_tb);
            wait until rising_edge(Clk_tb);
            wait for 1 ns;
            assert (Anode_tb = "0111" and Seg_tb = exp_s3)
                report "TB_Display_Controller failed digit 3: " & label_s
                severity error;
        end procedure;
    begin
        check_4_digits(x"0000", '0', SEG_0, SEG_BLANK, SEG_BLANK, SEG_BLANK, "0");
        check_4_digits(std_logic_vector(to_signed(1234, 16)), '0', SEG_4, SEG_3, SEG_2, SEG_1, "1234");
        check_4_digits(std_logic_vector(to_signed(9999, 16)), '0', SEG_9, SEG_9, SEG_9, SEG_9, "9999");
        check_4_digits(std_logic_vector(to_signed(-42, 16)), '0', SEG_2, SEG_4, SEG_BLANK, SEG_MINUS, "-42");
        check_4_digits(std_logic_vector(to_signed(-999, 16)), '0', SEG_9, SEG_9, SEG_9, SEG_MINUS, "-999");
        check_4_digits(std_logic_vector(to_signed(10000, 16)), '1', SEG_MINUS, SEG_MINUS, SEG_MINUS, SEG_MINUS, "10000 overflow");
        check_4_digits(std_logic_vector(to_signed(-1000, 16)), '1', SEG_MINUS, SEG_MINUS, SEG_MINUS, SEG_MINUS, "-1000 overflow");
        check_4_digits(x"8000", '1', SEG_MINUS, SEG_MINUS, SEG_MINUS, SEG_MINUS, "-32768 overflow");

        sim_done <= true;
        report "TB_Display_Controller completed successfully" severity note;
        wait;
    end process;

end Behavioral;
