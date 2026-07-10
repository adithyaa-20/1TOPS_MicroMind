class c_1701602_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701602_6;
    c_1701602_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzz1111x1110100zzx0z10z000xz11zzxxxzzzzxxzzxzxxzxxzxzxzxxzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
