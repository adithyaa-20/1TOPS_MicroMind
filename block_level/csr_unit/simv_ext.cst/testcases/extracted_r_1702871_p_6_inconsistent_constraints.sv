class c_1702871_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702871_6;
    c_1702871_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z1z1zxz111x1z01zz10z00z11zz1zxxxxzzxzzzzzxzzzxzzxzzzxzxxxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
