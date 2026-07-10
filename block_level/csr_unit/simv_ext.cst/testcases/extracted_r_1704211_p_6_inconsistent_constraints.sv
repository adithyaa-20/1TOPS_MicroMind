class c_1704211_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704211_6;
    c_1704211_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z000x01zx00xzz1z1z1zx1x1zz100xxzzxxxxxzzzzzzxzzzxxxzxzzxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
