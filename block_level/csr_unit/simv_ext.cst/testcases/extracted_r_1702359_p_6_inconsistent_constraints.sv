class c_1702359_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702359_6;
    c_1702359_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzxxx00zxx1011xx0z1z1z1zx01zx11zzxxxxxxzzzxzxxzxxzzzxzxxzxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
