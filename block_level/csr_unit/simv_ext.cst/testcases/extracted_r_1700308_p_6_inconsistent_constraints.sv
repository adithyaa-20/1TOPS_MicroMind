class c_1700308_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h15;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700308_6;
    c_1700308_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x110xx100x1x1010x10x1100x11z00xxxxxxzxxzxxzxxxzxxxzzxxxxxxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
