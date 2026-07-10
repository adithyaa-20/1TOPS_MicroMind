class c_1700494_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700494_6;
    c_1700494_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10000z00x0xxx000z0zx1xx10z101101zxzxzzzzzxzzzxzxxxzxzzzxzxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
