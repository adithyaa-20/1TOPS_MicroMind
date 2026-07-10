class c_1701755_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701755_6;
    c_1701755_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xzzz0z01x10zx00x1xz0xx00x0101xzxxzxxxxxxxxxzzzxzxxzxzzzzxzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
