class c_1703024_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703024_6;
    c_1703024_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100zx101z0001zx000110z01zz111111zxzxxxzzzxzxzzzxzzxzxxxzzxxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
