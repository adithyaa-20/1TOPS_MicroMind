class c_1703105_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703105_6;
    c_1703105_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0z1x0z1x00xxz00z0100zx0z1zz100zxzxzxzxxxzzxzxzxxxxzzzxxxxzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
