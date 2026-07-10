class c_1705104_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705104_6;
    c_1705104_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "11xz0xx11x1x0x1xz1xz111xx1xz0z10zzxxzxxxxxzzxzzzxzxzzzxxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
