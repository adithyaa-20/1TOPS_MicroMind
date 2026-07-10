class c_1702053_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702053_6;
    c_1702053_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z0zz1xzzxx0xzz0x1zz1xxxxxzx1zxzzxxxxzzxzzzzzxzxzzxxzxzxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
