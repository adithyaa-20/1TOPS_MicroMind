class c_1703349_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703349_6;
    c_1703349_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz011010zxzzxzz1z0x0010z10xx11xxzxzzxxzzzzzxzzxzzzzxxxxxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
