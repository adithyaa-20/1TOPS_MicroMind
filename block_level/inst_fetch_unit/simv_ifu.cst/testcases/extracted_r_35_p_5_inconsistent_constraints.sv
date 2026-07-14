class c_35_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_35_5;
    c_35_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0z0z11xz00zx10zz1xx0xx10zx01x011zzxzzzxzxzxzzzzxxxxzzxxzxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
