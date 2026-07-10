class c_1704547_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h5;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704547_6;
    c_1704547_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x10z1xz0z100xx0z100zxxz10xz1zxxzzxxxzzxzzzzzzzxxzxxxxzxxzzxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
