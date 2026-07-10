class c_1703844_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703844_6;
    c_1703844_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0zz0x1z1100x1001z10z1x01zzzx0zxxxxxxxxxxzxzzxxxzxzxzzxzxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
