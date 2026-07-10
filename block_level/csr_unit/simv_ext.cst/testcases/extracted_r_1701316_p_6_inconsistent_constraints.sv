class c_1701316_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701316_6;
    c_1701316_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0x1x1zx010xz0xxz1x11010zx100xxxzxxzzxxxzxzzzxzzzxzzxxxxxxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
