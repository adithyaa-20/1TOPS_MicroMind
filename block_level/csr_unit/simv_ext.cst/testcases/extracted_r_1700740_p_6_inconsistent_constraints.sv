class c_1700740_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700740_6;
    c_1700740_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x10xxxxx0x0x1zx0x1001010xzzxx1x0zzxxxzxxxzxxzxxxxzzzzxzzxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
