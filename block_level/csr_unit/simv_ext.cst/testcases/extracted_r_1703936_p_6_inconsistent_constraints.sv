class c_1703936_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703936_6;
    c_1703936_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101xzx1000xz1xxx1x0zz10xxzx01110zxxzzxzxxxxzzxxxzzzxxxzxzxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
