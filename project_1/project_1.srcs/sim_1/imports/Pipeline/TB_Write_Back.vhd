library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity TB_Write_Back is
end TB_Write_Back;

architecture Behavioral of TB_Write_Back is

    component Write_Back
        Port (
            ALU_Result : in  STD_LOGIC_VECTOR (15 downto 0);
            Reg_Dest   : in  STD_LOGIC_VECTOR (2 downto 0);
            Reg_Write  : in  STD_LOGIC;
            Div_Zero   : in  STD_LOGIC;
            WB_Data    : out STD_LOGIC_VECTOR (15 downto 0);
            WB_Addr    : out STD_LOGIC_VECTOR (2 downto 0);
            WB_WE      : out STD_LOGIC
        );
    end component;

    signal ALU_Result_tb : STD_LOGIC_VECTOR (15 downto 0) := (others => '0');
    signal Reg_Dest_tb   : STD_LOGIC_VECTOR (2 downto 0) := "000";
    signal Reg_Write_tb  : STD_LOGIC := '0';
    signal Div_Zero_tb   : STD_LOGIC := '0';
    signal WB_Data_tb    : STD_LOGIC_VECTOR (15 downto 0);
    signal WB_Addr_tb    : STD_LOGIC_VECTOR (2 downto 0);
    signal WB_WE_tb      : STD_LOGIC;

begin

    UUT : Write_Back
        port map (
            ALU_Result => ALU_Result_tb,
            Reg_Dest   => Reg_Dest_tb,
            Reg_Write  => Reg_Write_tb,
            Div_Zero   => Div_Zero_tb,
            WB_Data    => WB_Data_tb,
            WB_Addr    => WB_Addr_tb,
            WB_WE      => WB_WE_tb
        );

    stim_proc : process
        procedure check_case (
            res     : STD_LOGIC_VECTOR (15 downto 0);
            rd      : STD_LOGIC_VECTOR (2 downto 0);
            rw      : STD_LOGIC;
            dz      : STD_LOGIC;
            exp_we  : STD_LOGIC;
            label_s : string
        ) is
        begin
            ALU_Result_tb <= res;
            Reg_Dest_tb   <= rd;
            Reg_Write_tb  <= rw;
            Div_Zero_tb   <= dz;
            wait for 20 ns;
            assert (WB_Data_tb = res and WB_Addr_tb = rd and WB_WE_tb = exp_we)
                report "TB_Write_Back failed: " & label_s
                severity error;
        end procedure;
    begin
        check_case(x"1234", "001", '1', '0', '1', "Valid write to R1");
        check_case(x"ABCD", "111", '1', '0', '1', "Valid write to R7");
        check_case(x"1234", "001", '0', '0', '0', "Write disabled");
        check_case(x"0000", "010", '1', '1', '0', "Suppressed on Divide-by-zero");
        check_case(x"5678", "000", '1', '0', '0', "Suppressed for R0");

        report "TB_Write_Back completed successfully" severity note;
        wait;
    end process;

end Behavioral;
