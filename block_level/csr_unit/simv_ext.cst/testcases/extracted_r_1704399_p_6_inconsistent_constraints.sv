class c_1704399_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704399_6;
    c_1704399_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzz0z1x11z01xz000xx1x1zzxzzx00xzxzzzzxxzzzzzzzxxzxzzzzzzzzxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
