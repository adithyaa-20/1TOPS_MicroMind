class c_1702239_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702239_6;
    c_1702239_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00zzzzzx11zz1z1zz110001x1z11011zxzxzzxzzzzzzzzzzzzzzxzxxxxzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
