class c_1701702_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701702_6;
    c_1701702_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx000xx1xx1x0zxx11xz1z10zx10xz0xxxzxzxzxxzzxxzxzzxzxxxzxxzzzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
