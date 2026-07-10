class c_1701433_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701433_6;
    c_1701433_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x001xz1z01010xx10xx1zz00z1100x0xzzzzzzxzxzzxzzzxxxzzxzxzxxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
