class c_1702280_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702280_6;
    c_1702280_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xzx10z111x0zz01xzxzz00z101z10zz1zxzxxzzxzzxzzxxxzxxxzzxxzxxxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
