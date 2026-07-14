class c_420_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_420_5;
    c_420_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10zxx1xx110zxxxz0z0zzx1xzz00x0zzzxzzzzzzzzxxzzzzzxxxxzxxzzzzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
