class c_1703366_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703366_6;
    c_1703366_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0x01xz000xxz0z1z1x0zx00z1zz101xxxzxzzzzzxxzxzzxxzzzzxxxzxxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
