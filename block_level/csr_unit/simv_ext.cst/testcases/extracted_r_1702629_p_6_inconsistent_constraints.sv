class c_1702629_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702629_6;
    c_1702629_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00x10z0zz1z01101xxzx11xxz110x1xxxxzzxxzxzzxzzxzzzzzxzzzzzxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
