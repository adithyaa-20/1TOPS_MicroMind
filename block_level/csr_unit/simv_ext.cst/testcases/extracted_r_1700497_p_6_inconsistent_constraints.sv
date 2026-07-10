class c_1700497_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700497_6;
    c_1700497_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z0z0z1001101xz1zxxz10z10zz0z00zxxxzxxxzzzzxxxxxxzxxzxxzxzxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
