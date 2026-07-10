class c_1702550_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702550_6;
    c_1702550_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11x1zz1xz1z0z0z011z1x111zx1x0z01zxzxzxxzzxxxxxxxzxxxxxzzxxzxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
