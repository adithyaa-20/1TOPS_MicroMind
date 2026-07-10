class c_1704019_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704019_6;
    c_1704019_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1z1zx1xx10xz0xx1xzxz01zzz1x001xzxxzxxxxxxzzxxxzzzzxxxzxxzxzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
