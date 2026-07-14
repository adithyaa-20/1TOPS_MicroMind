class c_202_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_202_6;
    c_202_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0101z1z11xz011zzz100x1100xxz1z0zzxxzzzxzzxxxzxzzzzzxxzzzzzxxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
