class c_1702934_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h17;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702934_6;
    c_1702934_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x0x00x0zx10xxxz001zz10z1zx1x01xxxxzxxxxxxzzzzzxzxxxxzzxzzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
