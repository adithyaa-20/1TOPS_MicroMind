class c_1702982_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702982_6;
    c_1702982_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1xx111z10xxzzxz1100x00x10x11z00xzzzxxzxxzzxxzxxxzxzxzxzxzzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
