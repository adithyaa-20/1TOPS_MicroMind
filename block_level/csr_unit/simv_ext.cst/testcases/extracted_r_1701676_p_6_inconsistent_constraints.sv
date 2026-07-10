class c_1701676_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701676_6;
    c_1701676_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101001z110z11z1010zx1zzzzzz0x0x1xzzxxzzxzxzxzxxzzxxxzzxzzzzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
