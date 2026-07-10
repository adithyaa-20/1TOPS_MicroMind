class c_1704348_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h19;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704348_6;
    c_1704348_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011zx1x1z1x1xx1xzx0111x11101x1z1zzxxxxzzzxxxxxxxxzxxzzzzxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
