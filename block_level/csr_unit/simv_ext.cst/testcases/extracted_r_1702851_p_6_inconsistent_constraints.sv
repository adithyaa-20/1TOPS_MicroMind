class c_1702851_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702851_6;
    c_1702851_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zz0xzxx010z10x10x0111zzx00000zzxxzxxzzzxzzxxxxxxxxzxzxzxzxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
