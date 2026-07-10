class c_1703550_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703550_6;
    c_1703550_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zx101zxzz1x1z10x0z0111xz0x001xxzzzxzxxxzxzxzzxzzxxxzxzxzxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
