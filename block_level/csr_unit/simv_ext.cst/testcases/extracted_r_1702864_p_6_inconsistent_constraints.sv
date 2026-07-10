class c_1702864_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702864_6;
    c_1702864_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "100x1xzx10zzx00xz1xz1xzxx11xzxxxxxxzxzxzzxzzxxzxxzzzxxxzzzxxxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
