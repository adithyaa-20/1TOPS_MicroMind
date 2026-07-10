class c_1704178_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704178_6;
    c_1704178_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1xxxxzzxz1x10z0z111z00zxz1z001xxxzxxxxxxxxzzzxxxxxzzzxxxxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
