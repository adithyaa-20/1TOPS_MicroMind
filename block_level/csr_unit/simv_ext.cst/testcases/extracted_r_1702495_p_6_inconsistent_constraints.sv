class c_1702495_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702495_6;
    c_1702495_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zz0zx1z0xxzzz0zz1z0000x111011zxzxzzxxxxxxzxxxxxzxzxzzzxxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
