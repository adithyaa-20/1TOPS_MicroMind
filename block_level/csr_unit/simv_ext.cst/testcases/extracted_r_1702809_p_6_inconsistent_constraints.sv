class c_1702809_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702809_6;
    c_1702809_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxz1110xz0zzx1x111x0x000x1xxx01zxzxzzxzxzxxzzzzzzxzzxzzzzzzzzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
