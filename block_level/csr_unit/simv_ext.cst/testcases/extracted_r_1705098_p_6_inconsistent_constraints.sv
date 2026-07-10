class c_1705098_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705098_6;
    c_1705098_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0z00100x1zz00zzz1zx1zx1z1zxz0xzxzxzxxzxxxzzzzxxzzxxzxxzzzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
