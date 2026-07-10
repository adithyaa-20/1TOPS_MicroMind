class c_1704442_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704442_6;
    c_1704442_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01x1z10z1x0z1x1x11xz00x0zx00x1xzxzxzzxzxxzxxxzxzxzzzzxxxzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
