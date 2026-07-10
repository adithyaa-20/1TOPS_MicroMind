class c_1700614_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700614_6;
    c_1700614_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z01xx11011x100zxz1zzz0x1zz100x1zzzzzxxxzxxxxzzxxzxxzxzxzzxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
