class c_1704293_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704293_6;
    c_1704293_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx0zx1zxz0xzxxx00x1z10xx0111xz1zxzxxzzxxzxzxzxzxxxxxxxzzxzxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
