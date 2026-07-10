class c_1702080_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702080_6;
    c_1702080_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzx0x00zxxz11x11zz00x0xxxxz11zz1zxzxxxzzxzxzxxzxzzzzzxzxxzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
