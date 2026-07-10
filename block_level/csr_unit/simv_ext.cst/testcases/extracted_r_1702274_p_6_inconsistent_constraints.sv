class c_1702274_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702274_6;
    c_1702274_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1x11z1z00zxx111x0010x00z1100z11zzxxxxzxxzzzxzzxzzxxxzzxxzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
