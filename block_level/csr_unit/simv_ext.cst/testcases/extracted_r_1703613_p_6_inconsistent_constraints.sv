class c_1703613_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703613_6;
    c_1703613_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x0z00xx11010zz11000010x0zx1x011zxxzzxzzzxzzxzxxzzxxzxxzxzzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
