class c_1700643_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700643_6;
    c_1700643_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x010z00110zx1zzxz1zx10xzx0zxx0zzxxzxzzzzzxzzzxzxxzzxzxxzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
