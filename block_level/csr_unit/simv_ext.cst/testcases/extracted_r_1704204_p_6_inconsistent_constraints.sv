class c_1704204_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704204_6;
    c_1704204_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz001zx1001xz1z110xx000xxx0zz000zzxxzxxzzzzxzzxxzxxxzxzzxxxzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
