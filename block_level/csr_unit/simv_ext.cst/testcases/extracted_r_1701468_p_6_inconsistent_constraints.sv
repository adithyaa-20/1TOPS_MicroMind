class c_1701468_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701468_6;
    c_1701468_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011100x00z00100x0zz1xz11x0z1z1z1zzzxzzxxzzzzzzzzzxxzxzzzxxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
